[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][ValidateSet('Scan', 'Sync')][string]$Mode,
    [Parameter(Mandatory = $true)][string]$CorePath,
    [Parameter(Mandatory = $true)][string]$ProgressPath,
    [Parameter(Mandatory = $true)][string]$ResultPath,
    [string]$CodeCommand = 'code',
    [string]$UserDataDir = '',
    [string[]]$Targets = @(),
    [string]$CancelPath = ''
)

# 由 GUI 以隐藏的独立 PowerShell 进程启动。所有可能耗时的操作都在这里运行，
# 并通过 JSON 行（进度）和一个结果 JSON 文件把状态交给界面进程。

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0
$script:WorkerEncoding = New-Object System.Text.UTF8Encoding($false)

function Write-ProfileSyncWorkerEvent {
    param([Parameter(Mandatory = $true)][object]$Event)

    try {
        $json = $Event | ConvertTo-Json -Depth 8 -Compress
        [System.IO.File]::AppendAllText($script:ProgressPath, ($json + [Environment]::NewLine), $script:WorkerEncoding)
    } catch {
        # 进度文件写入失败不应阻断真正的同步结果；最终结果仍写入 ResultPath。
    }
}

function Write-ProfileSyncWorkerResult {
    param([Parameter(Mandatory = $true)][object]$Result)

    $json = $Result | ConvertTo-Json -Depth 12
    [System.IO.File]::WriteAllText($script:ResultPath, $json, $script:WorkerEncoding)
}

function New-ProfileSyncWorkerResult {
    param(
        [bool]$IsSuccess,
        [string]$ErrorMessage = '',
        [string]$ResultOutcome = 'error',
        [string]$CommandPath = '',
        [string]$ResolvedUserDataDir = '',
        [object]$ResultSnapshot = $null,
        [int]$Total = 0,
        [int]$InstalledCount = 0,
        [string[]]$Failures = @(),
        [bool]$WasCancelled = $false
    )

    $sourceIds = @()
    $profileRows = @()
    if ($null -ne $ResultSnapshot) {
        $sourceIds = @($ResultSnapshot.SourceExtensions)
        $profileRows = @($ResultSnapshot.Profiles)
    }

    return [pscustomobject]@{
        Success          = $IsSuccess
        Mode             = $Mode
        Error            = $ErrorMessage
        Outcome          = $ResultOutcome
        CodeCommand      = [string]$CodeCommand
        CodeCommandPath  = [string]$CommandPath
        UserDataDir      = [string]$ResolvedUserDataDir
        SourceExtensions = [string[]]@($sourceIds)
        Profiles         = [object[]]@($profileRows)
        Total            = $Total
        InstalledCount   = $InstalledCount
        Failures         = [string[]]@($Failures)
        Cancelled        = $WasCancelled
    }
}

try {
    if (-not (Test-Path -LiteralPath $CorePath -PathType Leaf)) {
        throw "找不到共享核心脚本：$CorePath"
    }
    . $CorePath

    $context = New-ProfileSyncContext -CodeCommand $CodeCommand -UserDataDir $UserDataDir

    Write-ProfileSyncWorkerEvent -Event ([pscustomobject]@{
        Type    = 'phase'
        Phase   = 'scan'
        Message = '正在读取 Default Profile 与自建 Profile…'
    })
    $snapshot = Get-ProfileSyncSnapshot -CodeCommandPath $context.CodeCommandPath -UserDataDir $context.UserDataDir

    if ($Mode -eq 'Scan') {
        $result = New-ProfileSyncWorkerResult -IsSuccess $true -ResultOutcome 'scanned' -CommandPath $context.CodeCommandPath -ResolvedUserDataDir $context.UserDataDir -ResultSnapshot $snapshot
        Write-ProfileSyncWorkerResult -Result $result
        exit 0
    }

    # Sync：重新读取当前状态，只接受界面中来自用户自建列表的名称。
    $lookup = @{}
    foreach ($profile in @($snapshot.Profiles)) {
        $lookup[([string]$profile.Name).ToLowerInvariant()] = $profile
    }
    $selectedNames = @()
    foreach ($target in @($Targets)) {
        $key = ([string]$target).Trim().ToLowerInvariant()
        if ($key.Length -eq 0) { continue }
        if (-not $lookup.ContainsKey($key)) {
            throw "找不到用户自建的目标 Profile：「$target」。"
        }
        $canonicalName = [string]$lookup[$key].Name
        if ($selectedNames -notcontains $canonicalName) { $selectedNames += $canonicalName }
    }
    if ($selectedNames.Count -eq 0) {
        throw '没有选择要同步的目标 Profile。'
    }

    $pending = @()
    foreach ($name in $selectedNames) {
        $entry = $lookup[$name.ToLowerInvariant()]
        if (@($entry.Missing).Count -gt 0) { $pending += $entry }
    }

    if ($pending.Count -eq 0) {
        $result = New-ProfileSyncWorkerResult -IsSuccess $true -ResultOutcome 'noop' -CommandPath $context.CodeCommandPath -ResolvedUserDataDir $context.UserDataDir -ResultSnapshot $snapshot
        Write-ProfileSyncWorkerResult -Result $result
        exit 0
    }

    $onEvent = {
        param($Event)
        Write-ProfileSyncWorkerEvent -Event $Event
    }

    $cancelProbe = $null
    if (-not [string]::IsNullOrWhiteSpace($CancelPath)) {
        $cancelProbe = { Test-Path -LiteralPath $CancelPath }
    }

    if ($null -ne $cancelProbe) {
        $install = Invoke-ProfileSyncInstall -CodeCommandPath $context.CodeCommandPath -Plan $pending -OnEvent $onEvent -CancelProbe $cancelProbe
    } else {
        $install = Invoke-ProfileSyncInstall -CodeCommandPath $context.CodeCommandPath -Plan $pending -OnEvent $onEvent
    }

    Write-ProfileSyncWorkerEvent -Event ([pscustomobject]@{
        Type    = 'phase'
        Phase   = 'refresh'
        Message = '正在重新读取 Profile 状态…'
    })
    $freshSnapshot = Get-ProfileSyncSnapshot -CodeCommandPath $context.CodeCommandPath -UserDataDir $context.UserDataDir

    $outcome = 'completed'
    if ($install.Cancelled) {
        $outcome = 'cancelled'
    } elseif (@($install.Failures).Count -gt 0) {
        $outcome = 'failed'
    }

    $result = New-ProfileSyncWorkerResult -IsSuccess $true -ResultOutcome $outcome -CommandPath $context.CodeCommandPath -ResolvedUserDataDir $context.UserDataDir -ResultSnapshot $freshSnapshot -Total $install.Total -InstalledCount $install.InstalledCount -Failures $install.Failures -WasCancelled $install.Cancelled
    Write-ProfileSyncWorkerResult -Result $result
    exit 0
} catch {
    $message = $_.Exception.Message
    try {
        $result = New-ProfileSyncWorkerResult -IsSuccess $false -ErrorMessage $message
        Write-ProfileSyncWorkerResult -Result $result
    } catch {
        # 若连结果文件都写不出，GUI 会根据工作进程退出且无结果文件来报告错误。
    }
    exit 1
}
