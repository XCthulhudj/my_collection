#Requires -Version 5.1

# VS Code Profile 扩展同步的共享核心逻辑。
# 由终端入口和 GUI 后台工作进程通过点源（dot-source）加载。本文件不包含交互提示，
# 也不在未经调用方确认的情况下执行安装。

Set-StrictMode -Version 2.0

function Resolve-ProfileSyncCodeCommand {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [string]$CodeCommand = 'code'
    )

    $command = Get-Command -Name $CodeCommand -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($null -ne $command) {
        if ($command.PSObject.Properties['Source'] -and -not [string]::IsNullOrWhiteSpace([string]$command.Source)) {
            return [string]$command.Source
        }
        if ($command.PSObject.Properties['Path'] -and -not [string]::IsNullOrWhiteSpace([string]$command.Path)) {
            return [string]$command.Path
        }
        throw "无法解析 VS Code 命令行：$CodeCommand"
    }

    if (Test-Path -LiteralPath $CodeCommand -PathType Leaf) {
        return (Resolve-Path -LiteralPath $CodeCommand).Path
    }

    throw "找不到 VS Code 命令行「$CodeCommand」。请确认 VS Code 已安装，且 `code` 在 PATH 中，或用 -CodeCommand 指定 code.cmd / code 的完整路径。"
}

function Resolve-ProfileSyncUserDataDir {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory = $true)][string]$CodeCommandPath,
        [string]$CodeCommand = 'code',
        [string]$UserDataDir = ''
    )

    if (-not [string]::IsNullOrWhiteSpace($UserDataDir)) {
        return $UserDataDir
    }

    $isInsiders = ([System.IO.Path]::GetFileNameWithoutExtension($CodeCommandPath) -match 'insiders') -or ($CodeCommand -match 'insiders')
    $folder = if ($isInsiders) { 'Code - Insiders' } else { 'Code' }

    if ($env:OS -eq 'Windows_NT') {
        if ([string]::IsNullOrWhiteSpace($env:APPDATA)) {
            throw '找不到 APPDATA，无法定位 VS Code 的 Profile 数据。'
        }
        return (Join-Path (Join-Path $env:APPDATA $folder) 'User')
    }

    $configRoot = if (-not [string]::IsNullOrWhiteSpace($env:XDG_CONFIG_HOME)) {
        $env:XDG_CONFIG_HOME
    } else {
        Join-Path $HOME '.config'
    }
    return (Join-Path (Join-Path $configRoot $folder) 'User')
}

function New-ProfileSyncContext {
    [CmdletBinding()]
    param(
        [string]$CodeCommand = 'code',
        [string]$UserDataDir = ''
    )

    $codeCommandPath = Resolve-ProfileSyncCodeCommand -CodeCommand $CodeCommand
    $resolvedUserDataDir = Resolve-ProfileSyncUserDataDir -CodeCommandPath $codeCommandPath -CodeCommand $CodeCommand -UserDataDir $UserDataDir
    return [pscustomobject]@{
        CodeCommand     = $CodeCommand
        CodeCommandPath = $codeCommandPath
        UserDataDir     = $resolvedUserDataDir
    }
}

function Get-ProfileSyncCustomProfiles {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)][string]$UserDataDir
    )

    $storagePath = Join-Path (Join-Path $UserDataDir 'globalStorage') 'storage.json'
    if (-not (Test-Path -LiteralPath $storagePath -PathType Leaf)) {
        throw "找不到 VS Code 的 Profile 数据：$storagePath。请确认已启动过 VS Code，且创建过自定义 Profile。"
    }

    try {
        $state = Get-Content -LiteralPath $storagePath -Raw -Encoding UTF8 | ConvertFrom-Json
    } catch {
        throw "无法解析 VS Code 的 Profile 数据：$($_.Exception.Message)"
    }

    $profiles = @()
    $profilesProperty = $state.PSObject.Properties['userDataProfiles']
    if ($null -eq $profilesProperty -or $null -eq $profilesProperty.Value) {
        return $profiles
    }

    foreach ($entry in @($profilesProperty.Value)) {
        if ($null -eq $entry) { continue }
        $nameProperty = $entry.PSObject.Properties['name']
        if ($null -eq $nameProperty) { continue }
        $name = [string]$nameProperty.Value
        if ([string]::IsNullOrWhiteSpace($name) -or $name -ieq 'Default') { continue }

        $location = ''
        $locationProperty = $entry.PSObject.Properties['location']
        if ($null -ne $locationProperty) { $location = [string]$locationProperty.Value }
        # Built-in profiles such as Agents are managed by VS Code and are not offered here.
        if ($location -match '^builtin[\\/]') { continue }
        if (@($profiles | Where-Object { $_.Name -ieq $name }).Count -gt 0) { continue }

        $profiles += [pscustomobject]@{ Name = $name; Location = $location }
    }
    return $profiles
}

function ConvertTo-ProfileSyncExtensionIds {
    [CmdletBinding()]
    param(
        [AllowEmptyCollection()][object[]]$Lines = @()
    )

    $ids = @()
    foreach ($item in @($Lines)) {
        if ($null -eq $item) { continue }
        $line = ([string]$item).Trim()
        if ($line.Length -eq 0) { continue }
        if ($line -notmatch '^[A-Za-z0-9][A-Za-z0-9._-]*\.[A-Za-z0-9][A-Za-z0-9._-]*$') {
            throw "无法解析 VS Code CLI 返回的扩展标识：$line"
        }
        if ($ids -notcontains $line) { $ids += $line }
    }
    return @($ids | Sort-Object)
}

function Invoke-ProfileSyncCodeCliRaw {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)][string]$CodeCommandPath,
        [Parameter(Mandatory = $true)][string[]]$CliArguments
    )

    $previousErrorAction = $ErrorActionPreference
    try {
        # Windows PowerShell turns native stderr lines into ErrorRecords. Temporarily
        # continue so a failed install returns a result and the batch can go on.
        $ErrorActionPreference = 'Continue'
        $global:LASTEXITCODE = 0
        $output = @(& $CodeCommandPath @CliArguments 2>&1)
        $exitCode = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $previousErrorAction
    }
    return [pscustomobject]@{
        ExitCode = $exitCode
        Lines    = @($output | ForEach-Object { "$_" })
    }
}

function Invoke-ProfileSyncCodeCli {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)][string]$CodeCommandPath,
        [Parameter(Mandatory = $true)][string[]]$CliArguments
    )

    $result = Invoke-ProfileSyncCodeCliRaw -CodeCommandPath $CodeCommandPath -CliArguments $CliArguments
    if ($result.ExitCode -ne 0) {
        $detail = (@($result.Lines) -join ' ').Trim()
        if ($detail.Length -gt 0) {
            throw "VS Code CLI 调用失败（退出码 $($result.ExitCode)）：$detail"
        }
        throw "VS Code CLI 调用失败（退出码 $($result.ExitCode)）：$($CliArguments -join ' ')"
    }
    return @($result.Lines | ForEach-Object { [string]$_ })
}

function Get-ProfileSyncExtensionIds {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)][string]$CodeCommandPath,
        [AllowNull()][string]$ProfileName
    )

    $cliArguments = @()
    if (-not [string]::IsNullOrWhiteSpace($ProfileName) -and $ProfileName -ine 'Default') {
        $cliArguments += @('--profile', $ProfileName)
    }
    $cliArguments += '--list-extensions'
    $lines = @(Invoke-ProfileSyncCodeCli -CodeCommandPath $CodeCommandPath -CliArguments $cliArguments)
    return @(ConvertTo-ProfileSyncExtensionIds -Lines $lines)
}

function Get-ProfileSyncSnapshot {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)][string]$CodeCommandPath,
        [Parameter(Mandatory = $true)][string]$UserDataDir
    )

    $customProfiles = @(Get-ProfileSyncCustomProfiles -UserDataDir $UserDataDir)
    $sourceIds = @(Get-ProfileSyncExtensionIds -CodeCommandPath $CodeCommandPath -ProfileName $null)
    $rows = @()

    foreach ($profile in $customProfiles) {
        $targetIds = @(Get-ProfileSyncExtensionIds -CodeCommandPath $CodeCommandPath -ProfileName $profile.Name)
        $missing = @($sourceIds | Where-Object { $targetIds -notcontains $_ })
        $rows += [pscustomobject]@{
            Name      = [string]$profile.Name
            Installed = [string[]]@($targetIds)
            Missing   = [string[]]@($missing)
        }
    }

    return [pscustomobject]@{
        SourceExtensions = [string[]]@($sourceIds)
        Profiles         = [object[]]@($rows)
    }
}

function Invoke-ProfileSyncInstall {
    <#
    .SYNOPSIS
    把已经确认的缺失扩展安装到指定 Profile，并在安装后重新读取目标列表复核。

    .DESCRIPTION
    Plan 中每个条目包含 Name 和 Missing。安装只针对 Missing 中的扩展 ID。
    安装失败不会中断后续条目；最终返回失败列表和逐 Profile 的复核结果。
    OnEvent 会在每个关键步骤收到一个带 Type 属性的对象，供终端显示或 GUI 写入进度。
    CancelProbe 在开始每个扩展前调用；返回 $true 时停止继续安装，但仍会复核已有目标。
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)][string]$CodeCommandPath,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][object[]]$Plan,
        [scriptblock]$OnEvent = $null,
        [scriptblock]$CancelProbe = $null
    )

    $entries = @($Plan)
    $total = 0
    foreach ($entry in $entries) { $total += @($entry.Missing).Count }

    $failures = New-Object 'System.Collections.Generic.List[string]'
    $verification = New-Object 'System.Collections.Generic.List[object]'
    $index = 0
    $installedCount = 0
    $cancelled = $false

    foreach ($entry in $entries) {
        foreach ($extensionId in @($entry.Missing)) {
            if ($null -ne $CancelProbe -and (& $CancelProbe)) {
                $cancelled = $true
                break
            }

            $index += 1
            $startEvent = [pscustomobject]@{
                Type      = 'install-start'
                Index     = $index
                Total     = $total
                Profile   = [string]$entry.Name
                Extension = [string]$extensionId
            }
            if ($null -ne $OnEvent) { & $OnEvent $startEvent }

            $installResult = Invoke-ProfileSyncCodeCliRaw -CodeCommandPath $CodeCommandPath -CliArguments @('--profile', [string]$entry.Name, '--install-extension', [string]$extensionId, '--force')
            $detail = (@($installResult.Lines) -join ' ').Trim()
            $ok = ($installResult.ExitCode -eq 0)
            if ($ok) {
                $installedCount += 1
            } else {
                $failures.Add("$($entry.Name) 安装 $extensionId 失败（退出码 $($installResult.ExitCode)）")
            }

            $resultEvent = [pscustomobject]@{
                Type      = 'install-result'
                Index     = $index
                Total     = $total
                Profile   = [string]$entry.Name
                Extension = [string]$extensionId
                Success   = $ok
                ExitCode  = [int]$installResult.ExitCode
                Detail    = [string]$detail
            }
            if ($null -ne $OnEvent) { & $OnEvent $resultEvent }
        }
        if ($cancelled) { break }
    }

    # Do not trust the install exit code alone: list each target again and compare.
    foreach ($entry in $entries) {
        $verifyEvent = $null
        try {
            $afterIds = @(Get-ProfileSyncExtensionIds -CodeCommandPath $CodeCommandPath -ProfileName $entry.Name)
            $stillMissing = @($entry.Missing | Where-Object { $afterIds -notcontains $_ })
            if ($stillMissing.Count -gt 0 -and -not $cancelled) {
                $failures.Add("$($entry.Name) 同步后仍缺少：$($stillMissing -join ', ')")
            }
            $verifyEvent = [pscustomobject]@{
                Type         = 'verify-result'
                Profile      = [string]$entry.Name
                Success      = ($stillMissing.Count -eq 0)
                StillMissing = [string[]]@($stillMissing)
                Error        = ''
            }
        } catch {
            $message = $_.Exception.Message
            $failures.Add("$($entry.Name) 安装后检查失败：$message")
            $verifyEvent = [pscustomobject]@{
                Type         = 'verify-result'
                Profile      = [string]$entry.Name
                Success      = $false
                StillMissing = [string[]]@()
                Error        = [string]$message
            }
        }
        $verification.Add($verifyEvent)
        if ($null -ne $OnEvent) { & $OnEvent $verifyEvent }
    }

    return [pscustomobject]@{
        Total          = $total
        InstalledCount = $installedCount
        Cancelled      = $cancelled
        Failures       = [string[]]$failures.ToArray()
        Verification   = [object[]]$verification.ToArray()
        TargetCount    = $entries.Count
        Success        = ($failures.Count -eq 0)
    }
}
