[CmdletBinding()]
param(
    [string[]]$TargetProfile = @(),

    [switch]$AllProfiles,

    [switch]$Preview,

    [switch]$Yes,

    [string]$CodeCommand = 'code',

    [string]$UserDataDir = ''
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0

try {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
} catch {
    # Redirected or custom consoles can reject the encoding change; text output still works.
}

. (Join-Path $PSScriptRoot 'profile-sync-core.ps1')

function Resolve-ProfileSelection {
    param([string]$Text, [string[]]$Allowed)

    $chosen = @()
    $errors = @()
    $tokens = @($Text -split '[,，\s]+' | Where-Object { $_.Length -gt 0 })
    if ($tokens.Count -eq 0) {
        return [pscustomobject]@{ Valid = $false; Names = @(); Errors = @('没有输入目标 Profile。') }
    }

    foreach ($token in $tokens) {
        $name = $null
        if ($token -match '^(?i:all|a|\*|全部)$') {
            foreach ($allowedName in $Allowed) {
                if ($chosen -notcontains $allowedName) { $chosen += $allowedName }
            }
            continue
        }

        if ($token -match '^\d+$') {
            $index = [int]$token
            if ($index -ge 1 -and $index -le $Allowed.Count) {
                $name = $Allowed[$index - 1]
            } else {
                $errors += "序号 $token 不存在"
                continue
            }
        } else {
            $matches = @($Allowed | Where-Object { $_ -ieq $token })
            if ($matches.Count -eq 1) {
                $name = $matches[0]
            } else {
                $errors += "找不到目标 Profile 「$token」"
                continue
            }
        }

        if ($chosen -notcontains $name) { $chosen += $name }
    }

    return [pscustomobject]@{
        Valid  = ($errors.Count -eq 0 -and $chosen.Count -gt 0)
        Names  = @($chosen)
        Errors = @($errors)
    }
}

try {
    if ($AllProfiles -and @($TargetProfile).Count -gt 0) {
        throw '不能同时使用 -AllProfiles 和 -TargetProfile。'
    }

    $context = New-ProfileSyncContext -CodeCommand $CodeCommand -UserDataDir $UserDataDir
    $snapshot = Get-ProfileSyncSnapshot -CodeCommandPath $context.CodeCommandPath -UserDataDir $context.UserDataDir
    $sourceIds = @($snapshot.SourceExtensions)
    $profiles = @($snapshot.Profiles)
    $allowedNames = @($profiles | ForEach-Object { $_.Name })

    Write-Host ''
    Write-Host 'VS Code Profile 扩展同步' -ForegroundColor Cyan
    Write-Host '────────────────────────'
    Write-Host "源：Default Profile，共 $($sourceIds.Count) 个扩展。"

    if ($sourceIds.Count -eq 0) {
        Write-Host 'Default Profile 没有安装扩展，无需同步。' -ForegroundColor Green
        exit 0
    }

    if ($allowedNames.Count -eq 0) {
        throw '没有找到可同步的自定义 Profile。请先在 VS Code 中创建一个命名 Profile。'
    }

    Write-Host ''
    Write-Host '目标 Profile（只列用户自建 Profile，内置 Profile 不纳入）：' -ForegroundColor DarkGray
    $inventory = @()
    for ($index = 0; $index -lt $allowedNames.Count; $index++) {
        $profile = $profiles[$index]
        $missing = @($profile.Missing)
        $targetIds = @($profile.Installed)
        $inventory += $profile
        Write-Host ("  [{0}] {1}  —— 缺 {2} 个（目标已有 {3} 个）" -f ($index + 1), $profile.Name, $missing.Count, $targetIds.Count)
    }

    if ($AllProfiles) {
        $selectedNames = @($allowedNames)
    } elseif (@($TargetProfile).Count -gt 0) {
        $resolution = Resolve-ProfileSelection -Text (@($TargetProfile) -join ',') -Allowed $allowedNames
        if (-not $resolution.Valid) {
            throw ("无效的 -TargetProfile：" + ($resolution.Errors -join '；'))
        }
        $selectedNames = @($resolution.Names)
    } else {
        while ($true) {
            $answer = Read-Host '请输入目标 Profile 的序号或名称，多个用逗号分隔；输入 A 同步全部，Q 退出'
            if ($answer -match '^\s*(q|quit|exit|退出)\s*$') {
                Write-Host '已退出。'
                exit 0
            }
            $resolution = Resolve-ProfileSelection -Text $answer -Allowed $allowedNames
            if ($resolution.Valid) {
                $selectedNames = @($resolution.Names)
                break
            }
            if ($resolution.Errors.Count -gt 0) {
                Write-Host ("  " + ($resolution.Errors -join '；')) -ForegroundColor Yellow
            } else {
                Write-Host '  请至少选择一个目标 Profile。' -ForegroundColor Yellow
            }
        }
    }

    $pending = @()
    foreach ($selectedName in $selectedNames) {
        $entry = @($inventory | Where-Object { $_.Name -ceq $selectedName })[0]
        if (@($entry.Missing).Count -gt 0) {
            $pending += $entry
        } else {
            Write-Host "[$selectedName] 已包含 Default 的全部扩展，无需安装。" -ForegroundColor Green
        }
    }

    if ($pending.Count -eq 0) {
        Write-Host '没有需要补充的扩展。' -ForegroundColor Green
        exit 0
    }

    Write-Host ''
    if ($Preview) {
        Write-Host '预览模式：以下是将会执行的命令，不会修改任何 Profile。' -ForegroundColor Cyan
        foreach ($entry in $pending) {
            foreach ($extensionId in @($entry.Missing)) {
                Write-Host ("  code --profile `"{0}`" --install-extension {1} --force" -f $entry.Name, $extensionId)
            }
        }
        exit 0
    }

    Write-Host '将安装以下缺失扩展：' -ForegroundColor Cyan
    foreach ($entry in $pending) {
        Write-Host ("  {0}（{1} 个）" -f $entry.Name, @($entry.Missing).Count)
        foreach ($extensionId in @($entry.Missing)) {
            Write-Host "    + $extensionId"
        }
    }

    if (-not $Yes) {
        $confirm = Read-Host '确认安装？输入 y 继续，其他任意键取消'
        if ($confirm -notmatch '^(?i:y|yes|是)$') {
            Write-Host '已取消，未做修改。'
            exit 0
        }
    }

    $onEvent = {
        param($Event)
        switch ($Event.Type) {
            'install-start' {
                Write-Host ("[{0}/{1}] {2} <- {3} ... " -f $Event.Index, $Event.Total, $Event.Profile, $Event.Extension) -NoNewline
            }
            'install-result' {
                if ($Event.Success) {
                    Write-Host '完成' -ForegroundColor Green
                } else {
                    Write-Host "失败（退出码 $($Event.ExitCode)）" -ForegroundColor Red
                    if ($Event.Detail.Length -gt 0) {
                        Write-Host "  $($Event.Detail)" -ForegroundColor DarkYellow
                    }
                }
            }
        }
    }

    $install = Invoke-ProfileSyncInstall -CodeCommandPath $context.CodeCommandPath -Plan $pending -OnEvent $onEvent

    Write-Host ''
    if ($install.Success) {
        Write-Host "同步完成：安装 $($install.InstalledCount) 个扩展；$($pending.Count) 个目标 Profile 已确认包含 Default 的扩展。" -ForegroundColor Green
        exit 0
    }

    Write-Host "同步结束，但有 $($install.Failures.Count) 个问题：" -ForegroundColor Red
    foreach ($issue in $install.Failures) { Write-Host "  - $issue" -ForegroundColor Red }
    exit 1
} catch {
    Write-Host ''
    Write-Host "错误：$($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
