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

function Get-ProfileSyncKeybindingsPath {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory = $true)][string]$UserDataDir,
        [AllowNull()][string]$Location = $null
    )

    if ([string]::IsNullOrWhiteSpace($Location)) {
        return (Join-Path $UserDataDir 'keybindings.json')
    }

    # location in storage.json is normally a short profile-folder name such as -6f33fb31.
    # Reject separators and dot-only names so it can only address a direct child of profiles/.
    if ($Location -notmatch '^[A-Za-z0-9_-][A-Za-z0-9._-]*$') {
        throw "Profile 的 location 不能安全地用作目录名：$Location"
    }
    return (Join-Path (Join-Path (Join-Path $UserDataDir 'profiles') $Location) 'keybindings.json')
}

function Remove-ProfileSyncJsonComments {
    [CmdletBinding()]
    param([AllowEmptyString()][AllowNull()][string]$Text = '')

    if ($null -eq $Text) { $Text = '' }
    $builder = New-Object System.Text.StringBuilder
    $length = $Text.Length
    $index = 0
    $inString = $false
    $escaped = $false

    # Replace comments with spaces while keeping the original length and line breaks.
    # That lets the editing helpers find positions in the comment-free text and map them
    # straight back to the original raw text.
    while ($index -lt $length) {
        $ch = $Text[$index]
        if ($inString) {
            [void]$builder.Append($ch)
            if ($escaped) { $escaped = $false }
            elseif ($ch -eq '\') { $escaped = $true }
            elseif ($ch -eq '"') { $inString = $false }
            $index += 1
            continue
        }
        if ($ch -eq '"') {
            $inString = $true
            [void]$builder.Append($ch)
            $index += 1
            continue
        }
        if ($ch -eq '/' -and ($index + 1) -lt $length) {
            $next = $Text[$index + 1]
            if ($next -eq '/') {
                [void]$builder.Append('  ')
                $index += 2
                while ($index -lt $length -and $Text[$index] -ne "`r" -and $Text[$index] -ne "`n") {
                    [void]$builder.Append(' ')
                    $index += 1
                }
                continue
            }
            if ($next -eq '*') {
                [void]$builder.Append('  ')
                $index += 2
                $closed = $false
                while ($index -lt $length) {
                    if ($Text[$index] -eq '*' -and ($index + 1) -lt $length -and $Text[$index + 1] -eq '/') {
                        [void]$builder.Append('  ')
                        $index += 2
                        $closed = $true
                        break
                    }
                    if ($Text[$index] -eq "`r" -or $Text[$index] -eq "`n") { [void]$builder.Append($Text[$index]) }
                    else { [void]$builder.Append(' ') }
                    $index += 1
                }
                if (-not $closed) { throw 'JSONC 块注释没有闭合。' }
                continue
            }
        }
        [void]$builder.Append($ch)
        $index += 1
    }
    if ($inString) { throw 'JSONC 字符串没有闭合。' }
    return $builder.ToString()
}

function Remove-ProfileSyncJsonTrailingCommas {
    [CmdletBinding()]
    param([AllowEmptyString()][AllowNull()][string]$Text = '')

    if ($null -eq $Text) { $Text = '' }
    $builder = New-Object System.Text.StringBuilder
    $length = $Text.Length
    $inString = $false
    $escaped = $false
    for ($index = 0; $index -lt $length; $index++) {
        $ch = $Text[$index]
        if ($inString) {
            [void]$builder.Append($ch)
            if ($escaped) { $escaped = $false }
            elseif ($ch -eq '\') { $escaped = $true }
            elseif ($ch -eq '"') { $inString = $false }
            continue
        }
        if ($ch -eq '"') {
            $inString = $true
            [void]$builder.Append($ch)
            continue
        }
        if ($ch -eq ',') {
            $look = $index + 1
            while ($look -lt $length -and ($Text[$look] -eq ' ' -or $Text[$look] -eq "`t" -or $Text[$look] -eq "`r" -or $Text[$look] -eq "`n")) {
                $look += 1
            }
            if ($look -lt $length -and ($Text[$look] -eq ']' -or $Text[$look] -eq '}')) { continue }
        }
        [void]$builder.Append($ch)
    }
    return $builder.ToString()
}

function ConvertFrom-ProfileSyncJsonc {
    [CmdletBinding()]
    param(
        [AllowEmptyString()][AllowNull()][string]$Text = '',
        [string]$SourceLabel = 'JSONC'
    )

    if ([string]::IsNullOrWhiteSpace($Text)) { return @() }

    try {
        $withoutComments = Remove-ProfileSyncJsonComments -Text $Text
        $clean = Remove-ProfileSyncJsonTrailingCommas -Text $withoutComments
    } catch {
        throw "无法解析 ${SourceLabel}：$($_.Exception.Message)"
    }

    $trimmed = $clean.TrimStart()
    if ($trimmed.Length -eq 0) { return @() }
    if ($trimmed[0] -ne '[') { throw "无法解析 ${SourceLabel}：顶层必须是数组。" }

    try {
        $parsed = $clean | ConvertFrom-Json -ErrorAction Stop
    } catch {
        throw "无法解析 ${SourceLabel}：$($_.Exception.Message)"
    }
    if ($null -eq $parsed) { return @() }
    if (-not ($parsed -is [System.Array])) { throw "无法解析 ${SourceLabel}：顶层必须是数组。" }
    return $parsed
}

function Read-ProfileSyncKeybindingsDocument {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [string]$Label = 'keybindings.json'
    )

    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        return [pscustomobject]@{
            Path    = [string]$Path
            Exists  = $false
            RawText = ''
            Entries = [object[]]@()
            HasBom  = $false
            NewLine = [Environment]::NewLine
        }
    }

    try {
        $bytes = [System.IO.File]::ReadAllBytes($Path)
        $raw = [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::UTF8)
    } catch {
        throw "无法读取 ${Label}：$($_.Exception.Message)"
    }

    $hasBom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
    try {
        $entries = @(ConvertFrom-ProfileSyncJsonc -Text $raw -SourceLabel $Label)
    } catch {
        throw $_.Exception.Message
    }
    foreach ($entry in $entries) {
        if ($null -eq $entry -or $entry -isnot [System.Management.Automation.PSCustomObject]) {
            throw "无法解析 ${Label}：每条快捷键规则必须是对象。"
        }
    }

    $newLine = if ($raw.Contains("`r`n")) { "`r`n" } else { "`n" }
    return [pscustomobject]@{
        Path    = [string]$Path
        Exists  = $true
        RawText = [string]$raw
        Entries = [object[]]@($entries)
        HasBom  = [bool]$hasBom
        NewLine = [string]$newLine
    }
}

function ConvertTo-ProfileSyncCanonicalJson {
    [CmdletBinding()]
    param([AllowNull()]$Value)

    if ($null -eq $Value) { return 'null' }
    if ($Value -is [string]) { return (ConvertTo-Json -InputObject ([string]$Value) -Compress) }
    if ($Value -is [bool]) { if ($Value) { return 'true' } else { return 'false' } }

    if ($Value -is [System.Management.Automation.PSCustomObject]) {
        $names = New-Object 'System.Collections.Generic.List[string]'
        foreach ($property in $Value.PSObject.Properties) { $names.Add([string]$property.Name) }
        $names.Sort([System.StringComparer]::Ordinal)
        $parts = @()
        foreach ($name in $names) {
            $encodedName = ConvertTo-Json -InputObject $name -Compress
            $encodedValue = ConvertTo-ProfileSyncCanonicalJson -Value $Value.PSObject.Properties[$name].Value
            $parts += ($encodedName + ':' + $encodedValue)
        }
        return ('{' + ($parts -join ',') + '}')
    }

    if ($Value -is [System.Collections.IDictionary]) {
        $names = @()
        foreach ($key in $Value.Keys) { $names += [string]$key }
        $names = [string[]]$names
        [Array]::Sort($names, [System.StringComparer]::Ordinal)
        $parts = @()
        foreach ($name in $names) {
            $encodedName = ConvertTo-Json -InputObject $name -Compress
            $encodedValue = ConvertTo-ProfileSyncCanonicalJson -Value $Value[$name]
            $parts += ($encodedName + ':' + $encodedValue)
        }
        return ('{' + ($parts -join ',') + '}')
    }

    if ($Value -is [System.Collections.IEnumerable]) {
        $parts = @()
        foreach ($item in $Value) {
            $parts += (ConvertTo-ProfileSyncCanonicalJson -Value $item)
        }
        return ('[' + ($parts -join ',') + ']')
    }

    return (ConvertTo-Json -InputObject $Value -Compress)
}

function Get-ProfileSyncKeybindingEffectiveKey {
    [CmdletBinding()]
    param([Parameter(Mandatory = $true)][object]$Entry)

    if ($Entry -isnot [System.Management.Automation.PSCustomObject]) { return '' }
    foreach ($propertyName in @('win', 'windows', 'key')) {
        $property = $Entry.PSObject.Properties[$propertyName]
        if ($null -ne $property -and $null -ne $property.Value) {
            $key = [string]$property.Value
            if (-not [string]::IsNullOrWhiteSpace($key)) {
                $normalized = ($key.Trim().ToLowerInvariant() -replace '\s+', ' ')
                $normalized = $normalized -replace '\s*\+\s*', '+'
                return $normalized
            }
        }
    }
    return ''
}

function Get-ProfileSyncKeybindingLabel {
    [CmdletBinding()]
    param([Parameter(Mandatory = $true)][object]$Entry)

    $key = ''
    foreach ($propertyName in @('win', 'windows', 'key')) {
        $property = $Entry.PSObject.Properties[$propertyName]
        if ($null -ne $property -and $null -ne $property.Value) {
            $candidate = [string]$property.Value
            if (-not [string]::IsNullOrWhiteSpace($candidate)) { $key = $candidate.Trim(); break }
        }
    }
    if ($key.Length -eq 0) { $key = '(当前平台无按键)' }

    $command = ''
    $commandProperty = $Entry.PSObject.Properties['command']
    if ($null -ne $commandProperty -and $null -ne $commandProperty.Value) { $command = [string]$commandProperty.Value }
    if ([string]::IsNullOrWhiteSpace($command)) { $command = '(空 command)' }

    $label = "$key  →  $command"
    $whenProperty = $Entry.PSObject.Properties['when']
    if ($null -ne $whenProperty -and $null -ne $whenProperty.Value) {
        $whenText = ([string]$whenProperty.Value -replace '\s+', ' ').Trim()
        if ($whenText.Length -gt 0) { $label += "  [when: $whenText]" }
    }
    if ($null -ne $Entry.PSObject.Properties['args']) { $label += '  [args]' }
    $systemWideProperty = $Entry.PSObject.Properties['systemWide']
    if ($null -ne $systemWideProperty -and $systemWideProperty.Value -eq $true) { $label += '  [systemWide]' }
    if ($command.StartsWith('-')) { $label += '  [移除规则]' }
    return $label
}

function Get-ProfileSyncKeybindingsSnapshot {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)][string]$UserDataDir
    )

    $customProfiles = @(Get-ProfileSyncCustomProfiles -UserDataDir $UserDataDir)
    $sourcePath = Get-ProfileSyncKeybindingsPath -UserDataDir $UserDataDir
    $sourceDoc = Read-ProfileSyncKeybindingsDocument -Path $sourcePath -Label 'Default Profile 的 keybindings.json'

    $sourceRules = @()
    for ($i = 0; $i -lt $sourceDoc.Entries.Count; $i++) {
        $entry = $sourceDoc.Entries[$i]
        $sourceRules += [pscustomobject]@{
            SourceIndex = $i
            Entry       = $entry
            Canonical   = (ConvertTo-ProfileSyncCanonicalJson -Value $entry)
            Key         = (Get-ProfileSyncKeybindingEffectiveKey -Entry $entry)
            Label       = (Get-ProfileSyncKeybindingLabel -Entry $entry)
        }
    }

    $rows = @()
    foreach ($profile in $customProfiles) {
        $row = [pscustomobject]@{
            Name         = [string]$profile.Name
            Location     = [string]$profile.Location
            Path         = ''
            TargetCount  = 0
            AlreadyCount = 0
            Missing      = [object[]]@()
            Conflicts    = [object[]]@()
            Error        = ''
        }

        try {
            if ([string]::IsNullOrWhiteSpace([string]$profile.Location)) {
                throw "Profile「$($profile.Name)」缺少 location，无法定位 keybindings.json。"
            }
            $path = Get-ProfileSyncKeybindingsPath -UserDataDir $UserDataDir -Location ([string]$profile.Location)
            $row.Path = $path
            $doc = Read-ProfileSyncKeybindingsDocument -Path $path -Label "Profile「$($profile.Name)」的 keybindings.json"
            $row.TargetCount = $doc.Entries.Count

            $targetCanonical = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
            $targetByKey = @{}
            foreach ($targetEntry in @($doc.Entries)) {
                [void]$targetCanonical.Add((ConvertTo-ProfileSyncCanonicalJson -Value $targetEntry))
                $targetKey = Get-ProfileSyncKeybindingEffectiveKey -Entry $targetEntry
                if ($targetKey.Length -gt 0) {
                    if (-not $targetByKey.ContainsKey($targetKey)) {
                        $targetByKey[$targetKey] = New-Object 'System.Collections.Generic.List[string]'
                    }
                    $targetByKey[$targetKey].Add((Get-ProfileSyncKeybindingLabel -Entry $targetEntry))
                }
            }

            $missing = @()
            $conflicts = @()
            $alreadyCount = 0
            foreach ($rule in $sourceRules) {
                if ($targetCanonical.Contains([string]$rule.Canonical)) {
                    $alreadyCount += 1
                    continue
                }
                if ($rule.Key.Length -gt 0 -and $targetByKey.ContainsKey([string]$rule.Key)) {
                    $conflicts += [pscustomobject]@{
                        SourceIndex       = [int]$rule.SourceIndex
                        Entry             = $rule.Entry
                        Canonical         = [string]$rule.Canonical
                        Key               = [string]$rule.Key
                        Label             = [string]$rule.Label
                        ConflictingLabels = [string[]]@($targetByKey[[string]$rule.Key] | ForEach-Object { [string]$_ })
                    }
                    continue
                }
                $missing += $rule
            }

            $row.AlreadyCount = $alreadyCount
            $row.Missing = [object[]]@($missing)
            $row.Conflicts = [object[]]@($conflicts)
        } catch {
            $row.Error = $_.Exception.Message
        }
        $rows += $row
    }

    return [pscustomobject]@{
        SourcePath    = [string]$sourcePath
        SourceCount   = [int]$sourceRules.Count
        SourceEntries = [object[]]@($sourceRules)
        Profiles      = [object[]]@($rows)
    }
}

function ConvertTo-ProfileSyncIndentedJson {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)][object]$Value,
        [string]$Indent = '    ',
        [string]$NewLine = [Environment]::NewLine
    )

    $json = ConvertTo-Json -InputObject $Value -Depth 20
    $lines = [regex]::Split($json, "\r?\n")
    $indented = @()
    foreach ($line in $lines) { $indented += ($Indent + $line) }
    return ($indented -join $NewLine)
}

function Get-ProfileSyncJsoncRootArrayBounds {
    [CmdletBinding()]
    param([Parameter(Mandatory = $true)][string]$Text)

    $length = $Text.Length
    $inString = $false
    $escaped = $false
    $depth = 0
    $openIndex = -1
    $closeIndex = -1
    for ($index = 0; $index -lt $length; $index++) {
        $ch = $Text[$index]
        if ($inString) {
            if ($escaped) { $escaped = $false }
            elseif ($ch -eq '\') { $escaped = $true }
            elseif ($ch -eq '"') { $inString = $false }
            continue
        }
        if ($ch -eq '"') { $inString = $true; continue }
        if ($ch -eq '[') {
            $depth += 1
            if ($depth -eq 1 -and $openIndex -lt 0) { $openIndex = $index }
        } elseif ($ch -eq ']') {
            if ($depth -gt 0) {
                $depth -= 1
                if ($depth -eq 0 -and $openIndex -ge 0) { $closeIndex = $index; break }
            }
        }
    }
    if ($openIndex -lt 0 -or $closeIndex -lt 0) { throw '顶层不是完整数组。' }
    return [pscustomobject]@{ OpenIndex = $openIndex; CloseIndex = $closeIndex }
}

function Add-ProfileSyncKeybindingText {
    <#
    .SYNOPSIS
    在现有 JSONC 数组文本的末尾插入若干条规则，保留原有文本、注释和条目顺序。
    #>
    [CmdletBinding()]
    param(
        [AllowEmptyString()][string]$Text = '',
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][object[]]$Entries = @(),
        [string]$NewLine = ''
    )

    $rules = @($Entries)
    if ($rules.Count -eq 0) { return $Text }
    if ([string]::IsNullOrEmpty($NewLine)) { $NewLine = [Environment]::NewLine }

    $blocks = @()
    foreach ($rule in $rules) {
        $blocks += (ConvertTo-ProfileSyncIndentedJson -Value $rule -Indent '    ' -NewLine $NewLine)
    }
    $blockText = $blocks -join (',' + $NewLine)

    if ([string]::IsNullOrWhiteSpace($Text)) {
        return ('[' + $NewLine + $blockText + $NewLine + ']' + $NewLine)
    }

    $withoutComments = Remove-ProfileSyncJsonComments -Text $Text
    $bounds = Get-ProfileSyncJsoncRootArrayBounds -Text $withoutComments
    $lastIndex = $bounds.CloseIndex - 1
    while ($lastIndex -gt $bounds.OpenIndex -and [char]::IsWhiteSpace($withoutComments[$lastIndex])) { $lastIndex -= 1 }

    $hasEntries = ($lastIndex -ne $bounds.OpenIndex)
    $comma = ''
    if ($hasEntries -and $withoutComments[$lastIndex] -ne ',') { $comma = ',' }
    $tail = $Text.Substring($lastIndex + 1)
    $insertion = $comma + $NewLine + $blockText
    if (-not ($tail.StartsWith("`r") -or $tail.StartsWith("`n"))) { $insertion += $NewLine }
    return ($Text.Substring(0, $lastIndex + 1) + $insertion + $tail)
}

function Invoke-ProfileSyncKeybindingsApply {
    <#
    .SYNOPSIS
    把计划中选中的缺失快捷键规则追加到对应 Profile 的 keybindings.json。

    .DESCRIPTION
    只追加：目标已有同规则会跳过，目标同键但内容不同会记为冲突并跳过。
    写入前备份已存在的目标文件；写入后重新解析并核对新增规则。每个 Profile 的
    失败单独记录，不阻断其它 Profile。
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)][string]$UserDataDir,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][object[]]$Plan
    )

    $runStamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
    $backupDir = Join-Path (Join-Path $UserDataDir 'profile-sync-backups') $runStamp
    $backupUsed = $false
    $profileResults = New-Object 'System.Collections.Generic.List[object]'
    $totalAdded = 0
    $totalAlready = 0
    $totalConflicts = 0
    $failureCount = 0

    foreach ($planEntry in @($Plan)) {
        $result = [pscustomobject]@{
            Name            = ''
            Path            = ''
            RequestedCount  = 0
            AddedCount      = 0
            AlreadyCount    = 0
            ConflictCount   = 0
            BackupPath      = ''
            Verified        = $false
            Error           = ''
            SkippedConflicts = [string[]]@()
        }

        try {
            $name = [string]$planEntry.Name
            $location = [string]$planEntry.Location
            $result.Name = $name
            $requested = @($planEntry.Missing)
            $result.RequestedCount = $requested.Count
            if ([string]::IsNullOrWhiteSpace($name)) { throw '计划条目缺少 Profile 名称。' }
            if ($requested.Count -eq 0) { throw "Profile「$name」没有选择要补的快捷键。" }
            if ([string]::IsNullOrWhiteSpace($location)) { throw "Profile「$name」缺少 location，无法定位 keybindings.json。" }

            $path = Get-ProfileSyncKeybindingsPath -UserDataDir $UserDataDir -Location $location
            $result.Path = $path
            $doc = Read-ProfileSyncKeybindingsDocument -Path $path -Label "Profile「$name」的 keybindings.json"

            $seenTarget = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
            $targetKeys = @{}
            foreach ($existing in @($doc.Entries)) {
                [void]$seenTarget.Add((ConvertTo-ProfileSyncCanonicalJson -Value $existing))
                $existingKey = Get-ProfileSyncKeybindingEffectiveKey -Entry $existing
                if ($existingKey.Length -gt 0) { $targetKeys[$existingKey] = $true }
            }

            $toAdd = New-Object 'System.Collections.Generic.List[object]'
            $alreadyCount = 0
            $conflictCount = 0
            $conflictLabels = New-Object 'System.Collections.Generic.List[string]'
            foreach ($item in $requested) {
                $rule = $item.Entry
                if ($null -eq $rule) { throw '计划条目缺少 Entry 数据。' }
                $canonical = ConvertTo-ProfileSyncCanonicalJson -Value $rule
                if ($seenTarget.Contains($canonical)) {
                    $alreadyCount += 1
                    continue
                }
                $ruleKey = Get-ProfileSyncKeybindingEffectiveKey -Entry $rule
                if ($ruleKey.Length -gt 0 -and $targetKeys.ContainsKey($ruleKey)) {
                    $conflictCount += 1
                    $conflictLabels.Add((Get-ProfileSyncKeybindingLabel -Entry $rule))
                    continue
                }
                $toAdd.Add([pscustomobject]@{ Entry = $rule; Canonical = $canonical })
            }
            $result.AlreadyCount = $alreadyCount
            $result.ConflictCount = $conflictCount
            $result.SkippedConflicts = [string[]]$conflictLabels.ToArray()

            if ($toAdd.Count -gt 0) {
                $entryObjects = @($toAdd | ForEach-Object { $_.Entry })
                $newText = Add-ProfileSyncKeybindingText -Text $doc.RawText -Entries $entryObjects -NewLine $doc.NewLine

                if ($doc.Exists) {
                    $backupFolder = Join-Path $backupDir $location
                    New-Item -ItemType Directory -Path $backupFolder -Force | Out-Null
                    $backupFile = Join-Path $backupFolder 'keybindings.json'
                    [System.IO.File]::Copy($path, $backupFile, $true)
                    $result.BackupPath = $backupFile
                    $backupUsed = $true
                }

                # Refuse to write if the file changed after it was read for this apply.
                $currentText = ''
                if (Test-Path -LiteralPath $path -PathType Leaf) {
                    $currentText = [System.IO.File]::ReadAllText($path, [System.Text.Encoding]::UTF8)
                }
                if ($currentText -cne $doc.RawText) {
                    throw "keybindings.json 在读取后被修改，已取消写入 Profile「$name」。请重新打开快捷键补缺。"
                }

                $encoding = New-Object System.Text.UTF8Encoding($doc.HasBom)
                $tempPath = $path + '.profile-sync-' + [guid]::NewGuid().ToString('N') + '.tmp'
                try {
                    [System.IO.File]::WriteAllText($tempPath, $newText, $encoding)
                    Move-Item -LiteralPath $tempPath -Destination $path -Force
                } finally {
                    if (Test-Path -LiteralPath $tempPath) {
                        Remove-Item -LiteralPath $tempPath -Force -ErrorAction SilentlyContinue
                    }
                }

                $afterDoc = Read-ProfileSyncKeybindingsDocument -Path $path -Label "Profile「$name」的 keybindings.json（写入后）"
                $afterSet = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
                foreach ($entry in @($afterDoc.Entries)) {
                    [void]$afterSet.Add((ConvertTo-ProfileSyncCanonicalJson -Value $entry))
                }
                $missingAfter = 0
                foreach ($added in $toAdd) {
                    if (-not $afterSet.Contains([string]$added.Canonical)) { $missingAfter += 1 }
                }
                if ($missingAfter -gt 0) {
                    throw "写入后复核失败：仍有 $missingAfter 条快捷键没有出现在 Profile「$name」中。"
                }
                $result.AddedCount = $toAdd.Count
            }
            $result.Verified = $true
        } catch {
            $result.Error = $_.Exception.Message
        }

        $totalAdded += $result.AddedCount
        $totalAlready += $result.AlreadyCount
        $totalConflicts += $result.ConflictCount
        if (-not [string]::IsNullOrWhiteSpace($result.Error)) { $failureCount += 1 }
        $profileResults.Add($result)
    }

    $backupRootOut = ''
    if ($backupUsed) { $backupRootOut = $backupDir }
    return [pscustomobject]@{
        Success       = ($failureCount -eq 0)
        AddedCount    = $totalAdded
        AlreadyCount  = $totalAlready
        ConflictCount = $totalConflicts
        FailureCount  = $failureCount
        Profiles      = [object[]]$profileResults.ToArray()
        BackupRoot    = $backupRootOut
    }
}
