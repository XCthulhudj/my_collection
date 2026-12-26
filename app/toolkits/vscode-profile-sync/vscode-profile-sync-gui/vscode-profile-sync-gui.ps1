[CmdletBinding()]
param(
    [string]$CodeCommand = 'code',
    [string]$UserDataDir = '',
    [switch]$SmokeTest
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()
[System.Windows.Forms.Application]::SetCompatibleTextRenderingDefault($false)
. (Join-Path $PSScriptRoot 'profile-sync-core.ps1')

$script:Ui = @{}
$script:App = @{
    CodeCommand           = $CodeCommand
    UserDataDir           = $UserDataDir
    Busy                  = $false
    BusyMode              = ''
    Snapshot              = $null
    WorkerProcess         = $null
    JobDir                = ''
    ProgressPath          = ''
    ResultPath            = ''
    CancelPath            = ''
    ProgressLinesSeen     = 0
    SelectedNamesForRescan = @()
    CloseAfterJob         = $false
    AllowClose            = $false
    SuppressSelectionEvents = $false
}

$script:Palette = @{
    Background     = [System.Drawing.ColorTranslator]::FromHtml('#F3F5F9')
    Surface        = [System.Drawing.ColorTranslator]::FromHtml('#FFFFFF')
    Ink            = [System.Drawing.ColorTranslator]::FromHtml('#0F172A')
    Secondary      = [System.Drawing.ColorTranslator]::FromHtml('#475569')
    Muted          = [System.Drawing.ColorTranslator]::FromHtml('#64748B')
    Border         = [System.Drawing.ColorTranslator]::FromHtml('#DCE3EC')
    Accent         = [System.Drawing.ColorTranslator]::FromHtml('#2563EB')
    AccentHover    = [System.Drawing.ColorTranslator]::FromHtml('#1D4ED8')
    AccentPressed  = [System.Drawing.ColorTranslator]::FromHtml('#1E40AF')
    AccentSoft     = [System.Drawing.ColorTranslator]::FromHtml('#DBEAFE')
    Hover          = [System.Drawing.ColorTranslator]::FromHtml('#F1F5F9')
    Pressed        = [System.Drawing.ColorTranslator]::FromHtml('#E2E8F0')
    RowDone        = [System.Drawing.ColorTranslator]::FromHtml('#F8FAFC')
    Green          = [System.Drawing.ColorTranslator]::FromHtml('#15803D')
    Amber          = [System.Drawing.ColorTranslator]::FromHtml('#B45309')
    Red            = [System.Drawing.ColorTranslator]::FromHtml('#B91C1C')
    DisabledSurface = [System.Drawing.ColorTranslator]::FromHtml('#E2E8F0')
    DisabledText    = [System.Drawing.ColorTranslator]::FromHtml('#94A3B8')
    DisabledBorder  = [System.Drawing.ColorTranslator]::FromHtml('#CBD5E1')
}

$script:WorkerScript = Join-Path $PSScriptRoot 'profile-sync-worker.ps1'
$script:CoreScript = Join-Path $PSScriptRoot 'profile-sync-core.ps1'
$script:PowerShellExe = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
if (-not (Test-Path -LiteralPath $script:PowerShellExe -PathType Leaf)) {
    $script:PowerShellExe = (Get-Process -Id $PID).Path
}
$script:Timer = [System.Windows.Forms.Timer]::new()
$script:Timer.Interval = 200

function New-ProfileSyncUiFont {
    param(
        [float]$Size = 9.5,
        [switch]$Bold,
        [string]$Family = 'Microsoft YaHei UI'
    )
    $style = [System.Drawing.FontStyle]::Regular
    if ($Bold) { $style = [System.Drawing.FontStyle]::Bold }
    try {
        return [System.Drawing.Font]::new($Family, $Size, $style)
    } catch {
        return [System.Drawing.Font]::new('Segoe UI', $Size, $style)
    }
}

function New-ProfileSyncLabel {
    param(
        [string]$Text = '',
        [float]$Size = 9.5,
        [switch]$Bold,
        [System.Drawing.Color]$Color,
        [string]$Family = 'Microsoft YaHei UI'
    )
    $label = [System.Windows.Forms.Label]::new()
    $label.Text = $Text
    $label.AutoSize = $true
    $label.Font = New-ProfileSyncUiFont -Size $Size -Bold:$Bold -Family $Family
    $label.ForeColor = $Color
    $label.BackColor = [System.Drawing.Color]::Transparent
    return $label
}

function New-ProfileSyncButton {
    param(
        [string]$Text,
        [int]$Width = 96,
        [ValidateSet('Primary', 'Secondary')][string]$Kind = 'Secondary'
    )
    $button = [System.Windows.Forms.Button]::new()
    $button.Text = $Text
    $button.Width = $Width
    $button.Height = 36
    $button.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $button.UseVisualStyleBackColor = $false
    $button.Cursor = [System.Windows.Forms.Cursors]::Hand
    $button.Font = New-ProfileSyncUiFont -Size 9.5
    $button.FlatAppearance.BorderSize = 1
    if ($Kind -eq 'Primary') {
        $button.BackColor = $script:Palette.Accent
        $button.ForeColor = [System.Drawing.Color]::White
        $button.FlatAppearance.BorderColor = $script:Palette.Accent
        $button.FlatAppearance.MouseOverBackColor = $script:Palette.AccentHover
        $button.FlatAppearance.MouseDownBackColor = $script:Palette.AccentPressed
    } else {
        $button.BackColor = $script:Palette.Surface
        $button.ForeColor = $script:Palette.Ink
        $button.FlatAppearance.BorderColor = $script:Palette.Border
        $button.FlatAppearance.MouseOverBackColor = $script:Palette.Hover
        $button.FlatAppearance.MouseDownBackColor = $script:Palette.Pressed
    }
    return $button
}

function New-ProfileSyncLink {
    param([string]$Text)
    $link = [System.Windows.Forms.LinkLabel]::new()
    $link.Text = $Text
    $link.AutoSize = $true
    $link.Font = New-ProfileSyncUiFont -Size 9.5
    $link.LinkColor = $script:Palette.Accent
    $link.ActiveLinkColor = $script:Palette.AccentPressed
    $link.VisitedLinkColor = $script:Palette.Accent
    $link.LinkBehavior = [System.Windows.Forms.LinkBehavior]::HoverUnderline
    $link.BackColor = [System.Drawing.Color]::Transparent
    $link.Margin = [System.Windows.Forms.Padding]::new(14, 0, 0, 0)
    return $link
}

function Set-ProfileSyncButtonStyle {
    param(
        [Parameter(Mandatory = $true)][System.Windows.Forms.Button]$Button,
        [bool]$Enabled,
        [ValidateSet('Primary', 'Secondary')][string]$Kind = 'Secondary'
    )

    $Button.Enabled = $Enabled
    if ($Kind -eq 'Primary') {
        if ($Enabled) {
            $Button.BackColor = $script:Palette.Accent
            $Button.ForeColor = [System.Drawing.Color]::White
            $Button.FlatAppearance.BorderColor = $script:Palette.Accent
            $Button.FlatAppearance.MouseOverBackColor = $script:Palette.AccentHover
            $Button.FlatAppearance.MouseDownBackColor = $script:Palette.AccentPressed
        } else {
            $Button.BackColor = $script:Palette.DisabledSurface
            $Button.ForeColor = $script:Palette.DisabledText
            $Button.FlatAppearance.BorderColor = $script:Palette.DisabledBorder
            $Button.FlatAppearance.MouseOverBackColor = $script:Palette.DisabledSurface
            $Button.FlatAppearance.MouseDownBackColor = $script:Palette.DisabledSurface
        }
    } elseif ($Enabled) {
        $Button.BackColor = $script:Palette.Surface
        $Button.ForeColor = $script:Palette.Ink
        $Button.FlatAppearance.BorderColor = $script:Palette.Border
        $Button.FlatAppearance.MouseOverBackColor = $script:Palette.Hover
        $Button.FlatAppearance.MouseDownBackColor = $script:Palette.Pressed
    } else {
        $Button.BackColor = $script:Palette.RowDone
        $Button.ForeColor = $script:Palette.DisabledText
        $Button.FlatAppearance.BorderColor = $script:Palette.DisabledBorder
        $Button.FlatAppearance.MouseOverBackColor = $script:Palette.RowDone
        $Button.FlatAppearance.MouseDownBackColor = $script:Palette.RowDone
    }
}

function Set-ProfileSyncStatus {
    param([string]$Text, [System.Drawing.Color]$Color)
    $script:Ui.StatusLabel.Text = $Text
    $script:Ui.StatusLabel.ForeColor = $Color
}

function Get-ProfileSyncSelectedNames {
    $names = @()
    $grid = $script:Ui.Grid
    if ($null -eq $grid) { return @() }
    foreach ($row in $grid.Rows) {
        if ($null -eq $row) { continue }
        $value = $row.Cells[0].Value
        if ($value -is [bool] -and $value) {
            $name = [string]$row.Tag
            if ($name.Length -gt 0) { $names += $name }
        }
    }
    return @($names)
}

function Find-ProfileSyncProfile {
    param([string]$Name)
    if ($null -eq $script:App.Snapshot) { return $null }
    foreach ($profile in @($script:App.Snapshot.Profiles)) {
        if ([string]$profile.Name -ceq $Name) { return $profile }
    }
    return $null
}

function Update-ProfileSyncSelectionUi {
    $ui = $script:Ui
    $snapshot = $script:App.Snapshot
    $selectedProfiles = @()

    if ($null -ne $snapshot) {
        foreach ($name in @(Get-ProfileSyncSelectedNames)) {
            $profile = Find-ProfileSyncProfile -Name $name
            if ($null -ne $profile) { $selectedProfiles += $profile }
        }
    }

    $missingTotal = 0
    foreach ($profile in $selectedProfiles) { $missingTotal += @($profile.Missing).Count }

    if ($null -eq $snapshot) {
        $detailsText = '尚未读取 Profile 数据。'
        $detailsColor = $script:Palette.Muted
    } elseif (@($snapshot.SourceExtensions).Count -eq 0) {
        $detailsText = "Default Profile 没有安装扩展，无需同步。`r`n`r`n请确认当前使用的 VS Code（稳定版或 Insiders）与 Profile 数据目录一致。"
        $detailsColor = $script:Palette.Muted
    } elseif (@($snapshot.Profiles).Count -eq 0) {
        $detailsText = "没有找到用户自建 Profile。`r`n`r`n请先在 VS Code 中创建命名 Profile（Default 和内置 Profile 不纳入），然后点击「刷新列表」。"
        $detailsColor = $script:Palette.Muted
    } elseif ($selectedProfiles.Count -eq 0) {
        $detailsText = "勾选上方 Profile 后，这里会列出将要补充的扩展 ID。`r`n`r`n预览只读取数据，不会安装或修改任何 Profile。"
        $detailsColor = $script:Palette.Muted
    } else {
        $lines = @()
        foreach ($profile in $selectedProfiles) {
            $missing = @($profile.Missing)
            $installed = @($profile.Installed)
            if ($lines.Count -gt 0) { $lines += '' }
            if ($missing.Count -eq 0) {
                $lines += "$($profile.Name)  ·  已包含 Default 的全部扩展（已有 $($installed.Count) 个）"
            } else {
                $lines += "$($profile.Name)  ·  缺 $($missing.Count) 个（已有 $($installed.Count) 个）"
                foreach ($extensionId in $missing) { $lines += "    + $extensionId" }
            }
        }
        $detailsText = $lines -join "`r`n"
        $detailsColor = $script:Palette.Ink
    }
    $ui.DetailsBox.Text = $detailsText
    $ui.DetailsBox.Select(0, 0)
    $ui.DetailsBox.ForeColor = $detailsColor

    if (-not $script:App.Busy) {
        Set-ProfileSyncButtonStyle -Button $ui.SyncButton -Enabled ($missingTotal -gt 0) -Kind Primary
        if ($missingTotal -gt 0) {
            $ui.SyncButton.Text = "同步所选（$missingTotal）…"
        } else {
            $ui.SyncButton.Text = '同步所选…'
        }
        $anyMissing = $false
        if ($null -ne $snapshot) {
            foreach ($profile in @($snapshot.Profiles)) {
                if (@($profile.Missing).Count -gt 0) { $anyMissing = $true; break }
            }
        }
        $ui.SelectMissingLink.Enabled = $anyMissing
        $ui.ClearSelectionLink.Enabled = ($selectedProfiles.Count -gt 0)

        if ($null -eq $snapshot) {
            Set-ProfileSyncStatus '尚未读取 Profile。' $script:Palette.Muted
        } elseif (@($snapshot.SourceExtensions).Count -eq 0) {
            Set-ProfileSyncStatus 'Default Profile 没有安装扩展，无需同步。' $script:Palette.Green
        } elseif (@($snapshot.Profiles).Count -eq 0) {
            Set-ProfileSyncStatus '未找到用户自建 Profile。' $script:Palette.Muted
        } elseif ($selectedProfiles.Count -eq 0) {
            Set-ProfileSyncStatus '就绪 · 勾选要同步的 Profile。' $script:Palette.Muted
        } elseif ($missingTotal -eq 0) {
            Set-ProfileSyncStatus '所选 Profile 已包含 Default 的全部扩展，无需同步。' $script:Palette.Green
        } else {
            Set-ProfileSyncStatus ("已选 $($selectedProfiles.Count) 个 Profile · 待安装 $missingTotal 个缺失扩展。") $script:Palette.Ink
        }
    }
}

function Apply-ProfileSyncSnapshot {
    param(
        [object[]]$SourceExtensions,
        [object[]]$Profiles,
        [string[]]$SelectedNames = @()
    )

    $ui = $script:Ui
    $script:App.SuppressSelectionEvents = $true
    try {
        $ui.Grid.Rows.Clear()
        foreach ($profile in @($Profiles)) {
            $name = [string]$profile.Name
            $installed = @($profile.Installed)
            $missing = @($profile.Missing)
            $statusText = if ($missing.Count -gt 0) { "缺少 $($missing.Count) 个" } else { '已包含全部' }
            $checked = (($SelectedNames -contains $name) -and ($missing.Count -gt 0))
            $rowIndex = $ui.Grid.Rows.Add([bool]$checked, $name, [int]$installed.Count, [int]$missing.Count, $statusText)
            $row = $ui.Grid.Rows[$rowIndex]
            $row.Tag = $name
            if ($missing.Count -gt 0) {
                $row.Cells[3].Style.ForeColor = $script:Palette.Amber
                $row.Cells[3].Style.Font = New-ProfileSyncUiFont -Size 9.5 -Bold
                $row.Cells[4].Style.ForeColor = $script:Palette.Amber
            } else {
                $row.DefaultCellStyle.BackColor = $script:Palette.RowDone
                $row.DefaultCellStyle.ForeColor = $script:Palette.Muted
                $row.Cells[4].Style.ForeColor = $script:Palette.Green
            }
        }
    } finally {
        $script:App.SuppressSelectionEvents = $false
    }

    $script:App.Snapshot = [pscustomobject]@{
        SourceExtensions = [string[]]@($SourceExtensions)
        Profiles         = [object[]]@($Profiles)
    }

    $sourceCount = @($script:App.Snapshot.SourceExtensions).Count
    $profileCount = @($script:App.Snapshot.Profiles).Count
    $totalMissing = 0
    foreach ($profile in @($script:App.Snapshot.Profiles)) { $totalMissing += @($profile.Missing).Count }

    if ($sourceCount -eq 0) {
        $ui.SummaryLabel.Text = '源：Default Profile · 0 个扩展（无需同步）'
    } elseif ($profileCount -eq 0) {
        $ui.SummaryLabel.Text = "源：Default Profile · $sourceCount 个扩展    未找到用户自建 Profile"
    } else {
        $ui.SummaryLabel.Text = "源：Default Profile · $sourceCount 个扩展    自建 Profile：$profileCount 个    缺失合计：$totalMissing 个"
    }

    Update-ProfileSyncSelectionUi
}

function Set-ProfileSyncBusyUi {
    param(
        [bool]$IsBusy,
        [string]$Mode = ''
    )

    $script:App.Busy = $IsBusy
    $script:App.BusyMode = $Mode
    $ui = $script:Ui

    Set-ProfileSyncButtonStyle -Button $ui.RefreshButton -Enabled (-not $IsBusy) -Kind Secondary
    Set-ProfileSyncButtonStyle -Button $ui.AdvancedButton -Enabled (-not $IsBusy) -Kind Secondary
    Set-ProfileSyncButtonStyle -Button $ui.KeybindingsButton -Enabled (-not $IsBusy) -Kind Secondary
    $ui.Grid.Enabled = -not $IsBusy
    Set-ProfileSyncButtonStyle -Button $ui.CloseButton -Enabled (-not $IsBusy) -Kind Secondary

    if ($IsBusy) {
        Set-ProfileSyncButtonStyle -Button $ui.SyncButton -Enabled $false -Kind Primary
        $ui.SelectMissingLink.Enabled = $false
        $ui.ClearSelectionLink.Enabled = $false
        $ui.ProgressBar.Visible = $true
        $ui.StopButton.Visible = ($Mode -eq 'Sync')
        Set-ProfileSyncButtonStyle -Button $ui.StopButton -Enabled ($Mode -eq 'Sync') -Kind Secondary
        $ui.StopButton.Text = '停止'
        if ($Mode -eq 'Scan') {
            $ui.ProgressBar.Style = [System.Windows.Forms.ProgressBarStyle]::Marquee
            $ui.ProgressBar.MarqueeAnimationSpeed = 28
        } else {
            $ui.ProgressBar.Style = [System.Windows.Forms.ProgressBarStyle]::Continuous
            $ui.ProgressBar.Value = 0
        }
    } else {
        $ui.StopButton.Visible = $false
        $ui.ProgressBar.Visible = $false
        Update-ProfileSyncSelectionUi
    }
}

function Start-ProfileSyncWorkerProcess {
    param(
        [ValidateSet('Scan', 'Sync')][string]$Mode,
        [string[]]$Targets = @()
    )

    $jobDir = Join-Path ([System.IO.Path]::GetTempPath()) ('vscode-profile-sync-' + [guid]::NewGuid().ToString('N'))
    [void][System.IO.Directory]::CreateDirectory($jobDir)
    $progressPath = Join-Path $jobDir 'progress.jsonl'
    $resultPath = Join-Path $jobDir 'result.json'
    $cancelPath = Join-Path $jobDir 'cancel.flag'

    $workerEsc = $script:WorkerScript.Replace("'", "''")
    $coreEsc = $script:CoreScript.Replace("'", "''")
    $progressEsc = $progressPath.Replace("'", "''")
    $resultEsc = $resultPath.Replace("'", "''")
    $cancelEsc = $cancelPath.Replace("'", "''")
    $codeEsc = [string]$script:App.CodeCommand
    $codeEsc = $codeEsc.Replace("'", "''")
    $userEsc = [string]$script:App.UserDataDir
    $userEsc = $userEsc.Replace("'", "''")
    $targetLiterals = @()
    foreach ($target in @($Targets)) {
        $targetLiterals += "'" + ([string]$target).Replace("'", "''") + "'"
    }

    $bootstrap = "& '$workerEsc' -Mode '$Mode' -CorePath '$coreEsc' -ProgressPath '$progressEsc' -ResultPath '$resultEsc' -CancelPath '$cancelEsc' -CodeCommand '$codeEsc' -UserDataDir '$userEsc' -Targets @(" + ($targetLiterals -join ',') + ')'
    $encoded = [Convert]::ToBase64String([System.Text.Encoding]::Unicode.GetBytes($bootstrap))
    $arguments = @('-NoLogo', '-NoProfile', '-NonInteractive', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Hidden', '-EncodedCommand', $encoded)

    try {
        $process = Start-Process -FilePath $script:PowerShellExe -ArgumentList $arguments -WindowStyle Hidden -PassThru
    } catch {
        try { Remove-Item -LiteralPath $jobDir -Recurse -Force -ErrorAction SilentlyContinue } catch {}
        throw
    }

    $script:App.WorkerProcess = $process
    $script:App.JobDir = $jobDir
    $script:App.ProgressPath = $progressPath
    $script:App.ResultPath = $resultPath
    $script:App.CancelPath = $cancelPath
    $script:App.ProgressLinesSeen = 0
    $script:App.CloseAfterJob = $false
    $script:Timer.Start()
}

function Handle-ProfileSyncWorkerEvent {
    param([object]$WorkerEvent)

    $ui = $script:Ui
    switch ([string]$WorkerEvent.Type) {
        'phase' {
            $phase = [string]$WorkerEvent.Phase
            if ($phase -eq 'scan') {
                Set-ProfileSyncStatus ([string]$WorkerEvent.Message) $script:Palette.Accent
            } elseif ($phase -eq 'refresh') {
                Set-ProfileSyncStatus ([string]$WorkerEvent.Message) $script:Palette.Accent
            }
        }
        'install-start' {
            $index = [int]$WorkerEvent.Index
            $total = [int]$WorkerEvent.Total
            if ($ui.ProgressBar.Maximum -ne $total -and $total -gt 0) {
                $ui.ProgressBar.Maximum = $total
            }
            $value = $index - 1
            if ($value -lt 0) { $value = 0 }
            if ($value -gt $ui.ProgressBar.Maximum) { $value = $ui.ProgressBar.Maximum }
            $ui.ProgressBar.Value = $value
            Set-ProfileSyncStatus ("正在安装 [$index/$total]  $($WorkerEvent.Profile) → $($WorkerEvent.Extension)") $script:Palette.Accent
        }
        'install-result' {
            $index = [int]$WorkerEvent.Index
            if ($index -le $ui.ProgressBar.Maximum) { $ui.ProgressBar.Value = $index }
        }
        'verify-result' {
            Set-ProfileSyncStatus ("正在复核 $($WorkerEvent.Profile)…") $script:Palette.Accent
        }
    }
}

function Read-ProfileSyncWorkerProgress {
    $path = $script:App.ProgressPath
    if ([string]::IsNullOrWhiteSpace($path) -or -not (Test-Path -LiteralPath $path -PathType Leaf)) { return }

    $text = ''
    try {
        $text = [System.IO.File]::ReadAllText($path, [System.Text.Encoding]::UTF8)
    } catch {
        return
    }
    if ($text.Length -eq 0) { return }

    $lines = [regex]::Split($text, "\r?\n")
    $index = [int]$script:App.ProgressLinesSeen
    while ($index -lt $lines.Count) {
        $line = $lines[$index].Trim()
        if ($line.Length -eq 0) { $index += 1; continue }
        try {
            $evt = $line | ConvertFrom-Json
        } catch {
            # 可能是尚未写完的半行，下一轮定时器再试。
            break
        }
        Handle-ProfileSyncWorkerEvent -WorkerEvent $evt
        $index += 1
    }
    $script:App.ProgressLinesSeen = $index
}

function Clear-ProfileSyncWorkerResources {
    $script:Timer.Stop()
    if ($null -ne $script:App.WorkerProcess) {
        try { $script:App.WorkerProcess.Dispose() } catch {}
    }
    $jobDir = [string]$script:App.JobDir
    $script:App.WorkerProcess = $null
    $script:App.JobDir = ''
    $script:App.ProgressPath = ''
    $script:App.ResultPath = ''
    $script:App.CancelPath = ''
    $script:App.ProgressLinesSeen = 0
    if (-not [string]::IsNullOrWhiteSpace($jobDir)) {
        try { Remove-Item -LiteralPath $jobDir -Recurse -Force -ErrorAction SilentlyContinue } catch {}
    }
}

function Complete-ProfileSyncWorker {
    $mode = [string]$script:App.BusyMode
    $exitCode = $null
    if ($null -ne $script:App.WorkerProcess) {
        try { $exitCode = $script:App.WorkerProcess.ExitCode } catch {}
    }

    $result = $null
    $readError = ''
    try {
        if (-not [string]::IsNullOrWhiteSpace($script:App.ResultPath) -and (Test-Path -LiteralPath $script:App.ResultPath -PathType Leaf)) {
            $raw = [System.IO.File]::ReadAllText($script:App.ResultPath, [System.Text.Encoding]::UTF8)
            if (-not [string]::IsNullOrWhiteSpace($raw)) { $result = $raw | ConvertFrom-Json }
        }
    } catch {
        $readError = $_.Exception.Message
    }

    Clear-ProfileSyncWorkerResources

    $script:App.Busy = $false
    $script:App.BusyMode = ''
    $script:App.Busy = $false
    $script:Ui.StopButton.Visible = $false
    $script:Ui.ProgressBar.Visible = $false
    Set-ProfileSyncButtonStyle -Button $script:Ui.RefreshButton -Enabled $true -Kind Secondary
    Set-ProfileSyncButtonStyle -Button $script:Ui.AdvancedButton -Enabled $true -Kind Secondary
    Set-ProfileSyncButtonStyle -Button $script:Ui.KeybindingsButton -Enabled $true -Kind Secondary
    $script:Ui.Grid.Enabled = $true
    Set-ProfileSyncButtonStyle -Button $script:Ui.CloseButton -Enabled $true -Kind Secondary

    if ($null -eq $result -or -not [bool]$result.Success) {
        $errorText = ''
        if ($null -ne $result -and $null -ne $result.Error -and -not [string]::IsNullOrWhiteSpace([string]$result.Error)) {
            $errorText = [string]$result.Error
        } elseif ($readError.Length -gt 0) {
            $errorText = $readError
        } else {
            $errorText = "后台进程没有返回有效结果（退出码 $exitCode）。"
        }

        if ($script:App.CloseAfterJob) {
            $script:App.CloseAfterJob = $false
            $script:App.AllowClose = $true
            $script:Ui.Form.Close()
            return
        }

        if ($mode -eq 'Scan') {
            $script:App.Snapshot = $null
            $script:Ui.Grid.Rows.Clear()
            $script:Ui.SummaryLabel.Text = '读取失败'
            Update-ProfileSyncSelectionUi
            $script:Ui.DetailsBox.Text = "无法读取 VS Code Profile 数据：`r`n$errorText`r`n`r`n可以点击「高级设置」指定 VS Code 命令（例如 code-insiders 或 code.cmd 的完整路径）和 User 数据目录。"
            $script:Ui.DetailsBox.Select(0, 0)
            $script:Ui.DetailsBox.ForeColor = $script:Palette.Red
            Set-ProfileSyncStatus '读取 Profile 失败' $script:Palette.Red
            [void][System.Windows.Forms.MessageBox]::Show($script:Ui.Form, "无法读取 VS Code Profile 数据：`r`n`r`n$errorText", '读取失败', [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Warning)
        } else {
            Update-ProfileSyncSelectionUi
            Set-ProfileSyncStatus "同步出错：$errorText" $script:Palette.Red
            [void][System.Windows.Forms.MessageBox]::Show($script:Ui.Form, "同步过程中出错：`r`n`r`n$errorText`r`n`r`n将重新读取 Profile 状态。", '同步出错', [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Warning)
            Start-ProfileSyncScan
        }
        return
    }

    if ($mode -eq 'Scan') {
        $selected = @($script:App.SelectedNamesForRescan)
        $script:App.SelectedNamesForRescan = @()
        Apply-ProfileSyncSnapshot -SourceExtensions @($result.SourceExtensions) -Profiles @($result.Profiles) -SelectedNames $selected
        return
    }

    $selectedBefore = @(Get-ProfileSyncSelectedNames)
    Apply-ProfileSyncSnapshot -SourceExtensions @($result.SourceExtensions) -Profiles @($result.Profiles) -SelectedNames $selectedBefore

    $outcome = [string]$result.Outcome
    $installed = 0
    if ($null -ne $result.InstalledCount) { $installed = [int]$result.InstalledCount }
    $failures = @($result.Failures)

    if ($outcome -eq 'completed') {
        Set-ProfileSyncStatus "同步完成：已安装 $installed 个扩展，所选 Profile 已复核。" $script:Palette.Green
    } elseif ($outcome -eq 'noop') {
        Set-ProfileSyncStatus '所选 Profile 已包含 Default 的全部扩展，无需安装。' $script:Palette.Green
    } elseif ($outcome -eq 'cancelled') {
        Set-ProfileSyncStatus "已停止：本次安装 $installed 个扩展；未安装的扩展仍显示在缺失列表中。" $script:Palette.Amber
    } else {
        Set-ProfileSyncStatus "同步结束：已安装 $installed 个扩展，但有 $($failures.Count) 个问题。" $script:Palette.Red
    }

    if ($script:App.CloseAfterJob) {
        $script:App.CloseAfterJob = $false
        $script:App.AllowClose = $true
        $script:Ui.Form.Close()
        return
    }

    if ($outcome -eq 'completed') {
        [void][System.Windows.Forms.MessageBox]::Show($script:Ui.Form, "同步完成：已安装 $installed 个扩展。`r`n`r`n已重新读取 Profile 状态。", '同步完成', [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
    } elseif ($outcome -eq 'noop') {
        [void][System.Windows.Forms.MessageBox]::Show($script:Ui.Form, '所选 Profile 已包含 Default 的全部扩展，无需安装。', '无需同步', [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
    } elseif ($outcome -eq 'cancelled') {
        [void][System.Windows.Forms.MessageBox]::Show($script:Ui.Form, "已停止同步：本次安装 $installed 个扩展。`r`n`r`n未安装的扩展仍显示在缺失列表中，可稍后重新同步。", '已停止', [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
    } else {
        $detail = (@($failures | Select-Object -First 8) -join "`r`n")
        $more = ''
        if ($failures.Count -gt 8) { $more = "`r`n…以及另外 $($failures.Count - 8) 项" }
        $message = "同步结束，但有 $($failures.Count) 个问题（已安装 $installed 个扩展）：`r`n`r`n$detail$more`r`n`r`n未补齐的扩展仍显示在缺失列表中，可再次同步重试。"
        [void][System.Windows.Forms.MessageBox]::Show($script:Ui.Form, $message, '同步未完全成功', [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Warning)
    }
}

function Invoke-ProfileSyncWorkerPoll {
    if ($null -eq $script:App.WorkerProcess) { return }
    Read-ProfileSyncWorkerProgress
    $exited = $false
    try { $exited = $script:App.WorkerProcess.HasExited } catch { $exited = $true }
    if ($exited) {
        Read-ProfileSyncWorkerProgress
        Complete-ProfileSyncWorker
    }
}

function Start-ProfileSyncScan {
    if ($script:App.Busy) { return }
    $script:App.SelectedNamesForRescan = @(Get-ProfileSyncSelectedNames)
    $script:Ui.SummaryLabel.Text = '正在读取 Default Profile 与自建 Profile…'
    $script:Ui.DetailsBox.Text = '正在读取 Profile 数据，请稍候…'
    $script:Ui.DetailsBox.Select(0, 0)
    $script:Ui.DetailsBox.ForeColor = $script:Palette.Muted
    Set-ProfileSyncBusyUi -IsBusy $true -Mode 'Scan'
    Set-ProfileSyncStatus '正在读取 Profile 列表…' $script:Palette.Accent
    try {
        Start-ProfileSyncWorkerProcess -Mode 'Scan' -Targets @()
    } catch {
        Set-ProfileSyncBusyUi -IsBusy $false
        $message = "无法启动后台读取进程：$($_.Exception.Message)"
        Set-ProfileSyncStatus $message $script:Palette.Red
        [void][System.Windows.Forms.MessageBox]::Show($script:Ui.Form, $message, '读取失败', [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Warning)
    }
}

function Start-ProfileSyncSelected {
    if ($script:App.Busy -or $null -eq $script:App.Snapshot) { return }

    $targets = @()
    $total = 0
    $lines = @()
    foreach ($name in @(Get-ProfileSyncSelectedNames)) {
        $profile = Find-ProfileSyncProfile -Name $name
        if ($null -eq $profile) { continue }
        $missingCount = @($profile.Missing).Count
        if ($missingCount -gt 0) {
            $targets += $name
            $total += $missingCount
            $lines += ("  · {0}：缺 {1} 个" -f $name, $missingCount)
        }
    }
    if ($targets.Count -eq 0) {
        Update-ProfileSyncSelectionUi
        return
    }

    $message = "将向选中的 Profile 补装 Default Profile 中缺少的扩展：`r`n`r`n" + ($lines -join "`r`n")
    $message += "`r`n`r`n共需安装 $total 个扩展。`r`n仅安装缺失项，不会卸载目标已有扩展，也不会修改设置、快捷键或代码片段。`r`n`r`n确认开始同步吗？"
    $answer = [System.Windows.Forms.MessageBox]::Show(
        $script:Ui.Form,
        $message,
        '确认同步',
        [System.Windows.Forms.MessageBoxButtons]::YesNo,
        [System.Windows.Forms.MessageBoxIcon]::Question,
        [System.Windows.Forms.MessageBoxDefaultButton]::Button2
    )
    if ($answer -ne [System.Windows.Forms.DialogResult]::Yes) { return }

    Set-ProfileSyncBusyUi -IsBusy $true -Mode 'Sync'
    $script:Ui.ProgressBar.Minimum = 0
    $script:Ui.ProgressBar.Maximum = [Math]::Max(1, $total)
    $script:Ui.ProgressBar.Value = 0
    Set-ProfileSyncStatus "正在准备同步 $($targets.Count) 个 Profile…" $script:Palette.Accent

    try {
        Start-ProfileSyncWorkerProcess -Mode 'Sync' -Targets $targets
    } catch {
        Set-ProfileSyncBusyUi -IsBusy $false
        $errorText = "无法启动后台同步进程：$($_.Exception.Message)"
        Set-ProfileSyncStatus $errorText $script:Palette.Red
        [void][System.Windows.Forms.MessageBox]::Show($script:Ui.Form, $errorText, '同步出错', [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Warning)
    }
}

function Request-ProfileSyncStop {
    if (-not $script:App.Busy -or $script:App.BusyMode -ne 'Sync') { return }
    try {
        [System.IO.File]::WriteAllText($script:App.CancelPath, 'cancel', [System.Text.Encoding]::UTF8)
    } catch {}
    Set-ProfileSyncButtonStyle -Button $script:Ui.StopButton -Enabled $false -Kind Secondary
    $script:Ui.StopButton.Text = '正在停止…'
    Set-ProfileSyncStatus '正在停止：会先完成当前正在安装的扩展…' $script:Palette.Amber
}

function Show-ProfileSyncSettingsDialog {
    if ($script:App.Busy) { return }

    $dialog = [System.Windows.Forms.Form]::new()
    $dialog.Text = '高级设置'
    $dialog.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedDialog
    $dialog.MaximizeBox = $false
    $dialog.MinimizeBox = $false
    $dialog.ShowInTaskbar = $false
    $dialog.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterParent
    $dialog.ClientSize = [System.Drawing.Size]::new(640, 330)
    $dialog.BackColor = $script:Palette.Surface
    $dialog.Font = New-ProfileSyncUiFont -Size 9.5

    $heading = New-ProfileSyncLabel -Text 'VS Code 连接设置' -Size 14 -Bold -Color $script:Palette.Ink
    $heading.Location = [System.Drawing.Point]::new(24, 18)
    $dialog.Controls.Add($heading)

    $intro = New-ProfileSyncLabel -Text '仅在自动定位失败或使用特殊安装位置时需要修改。' -Size 9 -Color $script:Palette.Muted
    $intro.Location = [System.Drawing.Point]::new(24, 52)
    $dialog.Controls.Add($intro)

    $codeLabel = New-ProfileSyncLabel -Text 'VS Code 命令行' -Size 9.5 -Bold -Color $script:Palette.Ink
    $codeLabel.Location = [System.Drawing.Point]::new(24, 92)
    $dialog.Controls.Add($codeLabel)

    $codeHint = New-ProfileSyncLabel -Text '默认 code。VS Code Insiders 可填 code-insiders，也可填 code.cmd 的完整路径。' -Size 8.5 -Color $script:Palette.Muted
    $codeHint.Location = [System.Drawing.Point]::new(24, 114)
    $dialog.Controls.Add($codeHint)

    $codeBox = [System.Windows.Forms.TextBox]::new()
    $codeBox.Location = [System.Drawing.Point]::new(24, 138)
    $codeBox.Size = [System.Drawing.Size]::new(592, 28)
    $codeBox.Font = [System.Drawing.Font]::new('Consolas', 10)
    $codeBox.Text = [string]$script:App.CodeCommand
    $codeBox.AccessibleName = 'VS Code 命令行'
    $dialog.Controls.Add($codeBox)

    $userLabel = New-ProfileSyncLabel -Text 'User 数据目录（可选）' -Size 9.5 -Bold -Color $script:Palette.Ink
    $userLabel.Location = [System.Drawing.Point]::new(24, 180)
    $dialog.Controls.Add($userLabel)

    $userHint = New-ProfileSyncLabel -Text '留空则按 VS Code 命令自动定位；特殊安装位置可填 ...\Code\User 目录。' -Size 8.5 -Color $script:Palette.Muted
    $userHint.Location = [System.Drawing.Point]::new(24, 202)
    $dialog.Controls.Add($userHint)

    $userBox = [System.Windows.Forms.TextBox]::new()
    $userBox.Location = [System.Drawing.Point]::new(24, 226)
    $userBox.Size = [System.Drawing.Size]::new(592, 28)
    $userBox.Font = [System.Drawing.Font]::new('Consolas', 10)
    $userBox.Text = [string]$script:App.UserDataDir
    $userBox.AccessibleName = 'User 数据目录'
    $dialog.Controls.Add($userBox)

    $resetButton = New-ProfileSyncButton -Text '恢复默认' -Width 88
    $resetButton.Location = [System.Drawing.Point]::new(24, 278)
    $dialog.Controls.Add($resetButton)

    $cancelButton = New-ProfileSyncButton -Text '取消' -Width 84
    $cancelButton.Location = [System.Drawing.Point]::new(436, 278)
    $dialog.Controls.Add($cancelButton)

    $okButton = New-ProfileSyncButton -Text '确定' -Width 84 -Kind Primary
    $okButton.Location = [System.Drawing.Point]::new(528, 278)
    $dialog.Controls.Add($okButton)

    $dialog.AcceptButton = $okButton
    $dialog.CancelButton = $cancelButton

    $resetButton.Add_Click({
        $codeBox.Text = 'code'
        $userBox.Text = ''
    })
    $okButton.Add_Click({
        $codeValue = $codeBox.Text.Trim()
        if ([string]::IsNullOrWhiteSpace($codeValue)) {
            [void][System.Windows.Forms.MessageBox]::Show($dialog, 'VS Code 命令不能为空。', '高级设置', [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Warning)
            return
        }
        $dialog.Tag = @{
            CodeCommand = $codeValue
            UserDataDir = $userBox.Text.Trim()
        }
        $dialog.DialogResult = [System.Windows.Forms.DialogResult]::OK
        $dialog.Close()
    })

    $result = $dialog.ShowDialog($script:Ui.Form)
    if ($result -eq [System.Windows.Forms.DialogResult]::OK -and $null -ne $dialog.Tag) {
        $script:App.CodeCommand = [string]$dialog.Tag.CodeCommand
        $script:App.UserDataDir = [string]$dialog.Tag.UserDataDir
        $dialog.Dispose()
        Start-ProfileSyncScan
    } else {
        $dialog.Dispose()
    }
}

function Show-ProfileSyncKeybindingsDialog {
    if ($script:App.Busy) { return }
    $pal = $script:Palette

    try {
        $context = New-ProfileSyncContext -CodeCommand $script:App.CodeCommand -UserDataDir $script:App.UserDataDir
        $snapshot = Get-ProfileSyncKeybindingsSnapshot -UserDataDir $context.UserDataDir
    } catch {
        [void][System.Windows.Forms.MessageBox]::Show(
            $script:Ui.Form,
            "无法读取 keybindings.json：`r`n`r`n$($_.Exception.Message)",
            '快捷键补缺',
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Warning
        )
        return
    }

    if ($snapshot.SourceCount -eq 0) {
        [void][System.Windows.Forms.MessageBox]::Show(
            $script:Ui.Form,
            'Default Profile 没有自定义快捷键，无需补缺。',
            '快捷键补缺',
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Information
        )
        return
    }
    if (@($snapshot.Profiles).Count -eq 0) {
        [void][System.Windows.Forms.MessageBox]::Show(
            $script:Ui.Form,
            '没有找到用户自建 Profile。',
            '快捷键补缺',
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Information
        )
        return
    }

    $missingEntries = @()
    $conflictLines = @()
    $errorLines = @()
    foreach ($profile in @($snapshot.Profiles)) {
        if (-not [string]::IsNullOrWhiteSpace([string]$profile.Error)) {
            $errorMessage = [string]$profile.Error
            if ($errorMessage.IndexOf([string]$profile.Name, [System.StringComparison]::OrdinalIgnoreCase) -lt 0) {
                $errorMessage = "[$($profile.Name)] $errorMessage"
            }
            $errorLines += $errorMessage
            continue
        }
        foreach ($item in @($profile.Missing)) {
            $rule = $item.Entry
            $keyText = [string]$item.Key
            if ([string]::IsNullOrWhiteSpace($keyText)) { $keyText = '(非 Windows 按键)' }

            $commandText = ''
            $commandProperty = $rule.PSObject.Properties['command']
            if ($null -ne $commandProperty -and $null -ne $commandProperty.Value) { $commandText = [string]$commandProperty.Value }
            if ([string]::IsNullOrWhiteSpace($commandText)) { $commandText = '(空命令)' }

            $noteParts = @()
            $whenProperty = $rule.PSObject.Properties['when']
            if ($null -ne $whenProperty -and $null -ne $whenProperty.Value) {
                $whenText = ([string]$whenProperty.Value -replace '\s+', ' ').Trim()
                if ($whenText.Length -gt 0) { $noteParts += $whenText }
            }
            if ($null -ne $rule.PSObject.Properties['args']) { $noteParts += '带参数' }
            $systemWideProperty = $rule.PSObject.Properties['systemWide']
            if ($null -ne $systemWideProperty -and $systemWideProperty.Value -eq $true) { $noteParts += '系统级' }
            if ($commandText.StartsWith('-')) { $noteParts += '移除规则' }
            $noteText = '—'
            if ($noteParts.Count -gt 0) { $noteText = $noteParts -join '；' }

            $missingEntries += [pscustomobject]@{
                Profile     = [string]$profile.Name
                Location    = [string]$profile.Location
                Item        = $item
                KeyText     = $keyText
                CommandText = $commandText
                NoteText    = $noteText
            }
        }
        foreach ($conflict in @($profile.Conflicts)) {
            $otherLabels = @($conflict.ConflictingLabels | Select-Object -First 2)
            $otherText = $otherLabels -join '；'
            if (@($conflict.ConflictingLabels).Count -gt 2) { $otherText += '；…' }
            $conflictCommand = ''
            $conflictCommandProperty = $conflict.Entry.PSObject.Properties['command']
            if ($null -ne $conflictCommandProperty -and $null -ne $conflictCommandProperty.Value) {
                $conflictCommand = [string]$conflictCommandProperty.Value
            }
            if ([string]::IsNullOrWhiteSpace($conflictCommand)) { $conflictCommand = $conflict.Label }
            $conflictLines += "· $($profile.Name)：按键 $($conflict.Key) 在目标里已被别的命令占用，因此不补 $conflictCommand。目标现有：$otherText"
        }
    }

    if ($missingEntries.Count -eq 0 -and $conflictLines.Count -eq 0 -and $errorLines.Count -eq 0) {
        [void][System.Windows.Forms.MessageBox]::Show(
            $script:Ui.Form,
            '没有可补的缺失快捷键。',
            '快捷键补缺',
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Information
        )
        return
    }

    $resolvedUserDataDir = [string]$context.UserDataDir
    $dialog = [System.Windows.Forms.Form]::new()
    $dialog.Text = '快捷键补缺'
    $dialog.ClientSize = [System.Drawing.Size]::new(900, 640)
    $dialog.MinimumSize = [System.Drawing.Size]::new(880, 560)
    $dialog.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterParent
    $dialog.MaximizeBox = $false
    $dialog.MinimizeBox = $false
    $dialog.ShowInTaskbar = $false
    $dialog.BackColor = $pal.Background
    $dialog.Font = New-ProfileSyncUiFont -Size 9.5

    $root = [System.Windows.Forms.TableLayoutPanel]::new()
    $root.Dock = [System.Windows.Forms.DockStyle]::Fill
    $root.ColumnCount = 1
    $root.RowCount = 3
    $root.BackColor = $pal.Background
    $root.Margin = [System.Windows.Forms.Padding]::new(0)
    $null = $root.ColumnStyles.Add([System.Windows.Forms.ColumnStyle]::new([System.Windows.Forms.SizeType]::Percent, 100))
    $null = $root.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Absolute, 80))
    $null = $root.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Percent, 100))
    $null = $root.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Absolute, 62))
    $dialog.Controls.Add($root)

    $header = [System.Windows.Forms.Panel]::new()
    $header.Dock = [System.Windows.Forms.DockStyle]::Fill
    $header.Margin = [System.Windows.Forms.Padding]::new(0)
    $header.BackColor = $pal.Surface
    $root.Controls.Add($header, 0, 0)

    $title = New-ProfileSyncLabel -Text '快捷键补缺' -Size 16 -Bold -Color $pal.Ink
    $title.Location = [System.Drawing.Point]::new(22, 12)
    $header.Controls.Add($title)

    $subtitle = New-ProfileSyncLabel -Text '从 Default Profile 补快捷键到其他 Profile：只补缺失，不覆盖已有；同一个按键已被占用时会跳过。' -Size 9.5 -Color $pal.Muted
    $subtitle.Location = [System.Drawing.Point]::new(24, 46)
    $header.Controls.Add($subtitle)

    $headerRule = [System.Windows.Forms.Panel]::new()
    $headerRule.Dock = [System.Windows.Forms.DockStyle]::Bottom
    $headerRule.Height = 1
    $headerRule.BackColor = $pal.Border
    $header.Controls.Add($headerRule)

    $body = [System.Windows.Forms.Panel]::new()
    $body.Dock = [System.Windows.Forms.DockStyle]::Fill
    $body.Margin = [System.Windows.Forms.Padding]::new(0)
    $body.BackColor = $pal.Background
    $body.Padding = [System.Windows.Forms.Padding]::new(20, 12, 20, 8)
    $root.Controls.Add($body, 0, 1)

    $bodyLayout = [System.Windows.Forms.TableLayoutPanel]::new()
    $bodyLayout.Dock = [System.Windows.Forms.DockStyle]::Fill
    $bodyLayout.ColumnCount = 1
    $bodyLayout.RowCount = 5
    $bodyLayout.BackColor = $pal.Background
    $bodyLayout.Margin = [System.Windows.Forms.Padding]::new(0)
    $null = $bodyLayout.ColumnStyles.Add([System.Windows.Forms.ColumnStyle]::new([System.Windows.Forms.SizeType]::Percent, 100))
    $null = $bodyLayout.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Absolute, 44))
    $null = $bodyLayout.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Absolute, 26))
    $null = $bodyLayout.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Percent, 100))
    $null = $bodyLayout.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Absolute, 22))
    $null = $bodyLayout.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Absolute, 104))
    $body.Controls.Add($bodyLayout)

    $summaryText = "Default Profile 共 $($snapshot.SourceCount) 条自定义快捷键；当前可补 $($missingEntries.Count) 条。"
    $extraSummary = @()
    if ($conflictLines.Count -gt 0) { $extraSummary += "$($conflictLines.Count) 条因按键已被占用而跳过" }
    if ($errorLines.Count -gt 0) { $extraSummary += "$($errorLines.Count) 个 Profile 的配置文件无法读取" }
    if ($extraSummary.Count -gt 0) { $summaryText += "`r`n另有 " + ($extraSummary -join '、') + "（详见下方）。" }
    $summaryLabel = New-ProfileSyncLabel -Text $summaryText -Size 10 -Color $pal.Ink
    $summaryLabel.Dock = [System.Windows.Forms.DockStyle]::Fill
    $summaryLabel.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft
    $summaryLabel.AutoSize = $false
    $bodyLayout.Controls.Add($summaryLabel, 0, 0)

    $listTitle = New-ProfileSyncLabel -Text '请勾选要补入的快捷键（点击每行左侧方框；默认都不勾选）' -Size 9.5 -Color $pal.Secondary
    $listTitle.Dock = [System.Windows.Forms.DockStyle]::Fill
    $listTitle.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft
    $listTitle.AutoSize = $false
    $bodyLayout.Controls.Add($listTitle, 0, 1)

    $missingList = [System.Windows.Forms.ListView]::new()
    $missingList.Dock = [System.Windows.Forms.DockStyle]::Fill
    $missingList.Margin = [System.Windows.Forms.Padding]::new(0, 0, 0, 8)
    $missingList.View = [System.Windows.Forms.View]::Details
    $missingList.CheckBoxes = $true
    $missingList.FullRowSelect = $true
    $missingList.HideSelection = $false
    $missingList.MultiSelect = $true
    $missingList.GridLines = $true
    $missingList.HeaderStyle = [System.Windows.Forms.ColumnHeaderStyle]::Nonclickable
    $missingList.ShowItemToolTips = $true
    $missingList.Font = New-ProfileSyncUiFont -Size 9.5
    $missingList.BackColor = $pal.Surface
    $missingList.ForeColor = $pal.Ink
    $missingList.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
    $missingList.AccessibleName = '可补快捷键列表'
    $null = $missingList.Columns.Add('目标 Profile', 120)
    $null = $missingList.Columns.Add('快捷键', 135)
    $null = $missingList.Columns.Add('命令', 350)
    $null = $missingList.Columns.Add('条件 / 备注', 225)
    foreach ($missingEntry in $missingEntries) {
        $listItem = [System.Windows.Forms.ListViewItem]::new([string]$missingEntry.Profile)
        [void]$listItem.SubItems.Add([string]$missingEntry.KeyText)
        [void]$listItem.SubItems.Add([string]$missingEntry.CommandText)
        [void]$listItem.SubItems.Add([string]$missingEntry.NoteText)
        $listItem.Tag = $missingEntry
        $listItem.ToolTipText = "快捷键：$($missingEntry.KeyText)`r`n命令：$($missingEntry.CommandText)`r`n条件 / 备注：$($missingEntry.NoteText)"
        [void]$missingList.Items.Add($listItem)
    }
    $bodyLayout.Controls.Add($missingList, 0, 2)

    $noticeLines = @()
    if ($conflictLines.Count -gt 0) {
        $noticeLines += '这些默认快捷键不会补入（按键在目标里已被占用）：'
        $noticeLines += @($conflictLines | Select-Object -First 4)
        if ($conflictLines.Count -gt 4) { $noticeLines += "· 另有 $($conflictLines.Count - 4) 条按键冲突未列出。" }
    }
    if ($errorLines.Count -gt 0) {
        if ($noticeLines.Count -gt 0) { $noticeLines += '' }
        $noticeLines += '这些 Profile 的 keybindings.json 无法读取（本次不会修改它）：'
        $noticeLines += @($errorLines | Select-Object -First 2)
        if ($errorLines.Count -gt 2) { $noticeLines += "· 另有 $($errorLines.Count - 2) 个读取失败未列出。" }
    }
    if ($noticeLines.Count -eq 0) {
        $noticeLines += '只把缺失的快捷键追加到目标 keybindings.json 的末尾；不会删除或修改目标已有的快捷键。写入前会备份原文件。'
    }
    $noticeTitleText = '说明'
    $noticeTitleColor = $pal.Secondary
    if ($conflictLines.Count -gt 0 -or $errorLines.Count -gt 0) {
        $noticeTitleText = '已跳过 / 无法读取（请留意）'
        $noticeTitleColor = $pal.Amber
    }
    $noticeTitle = New-ProfileSyncLabel -Text $noticeTitleText -Size 9.5 -Bold -Color $noticeTitleColor
    $noticeTitle.Dock = [System.Windows.Forms.DockStyle]::Fill
    $noticeTitle.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft
    $noticeTitle.AutoSize = $false
    $bodyLayout.Controls.Add($noticeTitle, 0, 3)

    $noticeBox = [System.Windows.Forms.TextBox]::new()
    $noticeBox.Dock = [System.Windows.Forms.DockStyle]::Fill
    $noticeBox.Margin = [System.Windows.Forms.Padding]::new(0)
    $noticeBox.Multiline = $true
    $noticeBox.ReadOnly = $true
    $noticeBox.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
    $noticeBox.BackColor = $pal.Surface
    $noticeBox.ForeColor = $pal.Secondary
    $noticeBox.Font = New-ProfileSyncUiFont -Size 9
    $noticeBox.ScrollBars = [System.Windows.Forms.ScrollBars]::Vertical
    $noticeBox.WordWrap = $true
    $noticeBox.TabStop = $false
    $noticeBox.AccessibleName = '冲突与说明'
    $noticeBox.Text = $noticeLines -join "`r`n"
    $noticeBox.Select(0, 0)
    $bodyLayout.Controls.Add($noticeBox, 0, 4)

    $footer = [System.Windows.Forms.Panel]::new()
    $footer.Dock = [System.Windows.Forms.DockStyle]::Fill
    $footer.Margin = [System.Windows.Forms.Padding]::new(0)
    $footer.BackColor = $pal.Surface
    $root.Controls.Add($footer, 0, 2)

    $dialogStatus = New-ProfileSyncLabel -Text "已勾选 0 条，共可补 $($missingEntries.Count) 条" -Size 9.5 -Color $pal.Muted
    $dialogStatus.Location = [System.Drawing.Point]::new(20, 23)
    $footer.Controls.Add($dialogStatus)

    $footerFlow = [System.Windows.Forms.FlowLayoutPanel]::new()
    $footerFlow.Dock = [System.Windows.Forms.DockStyle]::Right
    $footerFlow.Width = 500
    $footerFlow.FlowDirection = [System.Windows.Forms.FlowDirection]::RightToLeft
    $footerFlow.WrapContents = $false
    $footerFlow.BackColor = $pal.Surface
    $footerFlow.Padding = [System.Windows.Forms.Padding]::new(0, 13, 18, 0)
    $footerFlow.Margin = [System.Windows.Forms.Padding]::new(0)
    $footer.Controls.Add($footerFlow)

    $applyButton = New-ProfileSyncButton -Text '补入所选…' -Width 148 -Kind Primary
    $applyButton.Margin = [System.Windows.Forms.Padding]::new(8, 0, 0, 0)
    Set-ProfileSyncButtonStyle -Button $applyButton -Enabled $false -Kind Primary
    $closeButton = New-ProfileSyncButton -Text '关闭' -Width 86
    $closeButton.Margin = [System.Windows.Forms.Padding]::new(8, 0, 0, 0)
    $clearAllButton = New-ProfileSyncButton -Text '全部取消' -Width 96
    $clearAllButton.Margin = [System.Windows.Forms.Padding]::new(8, 0, 0, 0)
    $selectAllButton = New-ProfileSyncButton -Text '全选可补项' -Width 104
    $selectAllButton.Margin = [System.Windows.Forms.Padding]::new(8, 0, 0, 0)
    $footerFlow.Controls.Add($applyButton)
    $footerFlow.Controls.Add($closeButton)
    $footerFlow.Controls.Add($clearAllButton)
    $footerFlow.Controls.Add($selectAllButton)

    $dialog.CancelButton = $closeButton
    $dialog.ActiveControl = $missingList
    $dialog.Add_Shown({ $missingList.Focus() })

    $missingList.Add_ItemChecked({
        param($sender, $eventArgs)
        $checkedCount = @($missingList.CheckedItems).Count
        $dialogStatus.Text = "已勾选 $checkedCount 条，共可补 $($missingEntries.Count) 条"
        Set-ProfileSyncButtonStyle -Button $applyButton -Enabled ($checkedCount -gt 0) -Kind Primary
    })
    $selectAllButton.Add_Click({
        for ($i = 0; $i -lt $missingList.Items.Count; $i++) { $missingList.Items[$i].Checked = $true }
        $dialogStatus.Text = "已勾选 $($missingList.Items.Count) 条，共可补 $($missingEntries.Count) 条"
        Set-ProfileSyncButtonStyle -Button $applyButton -Enabled ($missingList.Items.Count -gt 0) -Kind Primary
    })
    $clearAllButton.Add_Click({
        for ($i = 0; $i -lt $missingList.Items.Count; $i++) { $missingList.Items[$i].Checked = $false }
        $dialogStatus.Text = "已勾选 0 条，共可补 $($missingEntries.Count) 条"
        Set-ProfileSyncButtonStyle -Button $applyButton -Enabled $false -Kind Primary
    })
    $closeButton.Add_Click({ $dialog.Close() })
    $applyButton.Add_Click({
        $selectedIndexes = @()
        for ($i = 0; $i -lt $missingList.Items.Count; $i++) {
            if ($missingList.Items[$i].Checked) { $selectedIndexes += $i }
        }
        if ($selectedIndexes.Count -eq 0) {
            [void][System.Windows.Forms.MessageBox]::Show(
                $dialog,
                '还没有勾选要补的快捷键。',
                '快捷键补缺',
                [System.Windows.Forms.MessageBoxButtons]::OK,
                [System.Windows.Forms.MessageBoxIcon]::Information
            )
            return
        }

        $itemsByProfile = @{}
        $locations = @{}
        $profileOrder = @()
        foreach ($index in $selectedIndexes) {
            $selected = $missingEntries[$index]
            $profileName = [string]$selected.Profile
            if (-not $itemsByProfile.ContainsKey($profileName)) {
                $itemsByProfile[$profileName] = @()
                $locations[$profileName] = [string]$selected.Location
                $profileOrder += $profileName
            }
            $itemsByProfile[$profileName] += $selected.Item
        }

        $plan = @()
        $planLines = @()
        $totalSelected = 0
        foreach ($profileName in $profileOrder) {
            $selectedItems = @($itemsByProfile[$profileName])
            $totalSelected += $selectedItems.Count
            $planLines += ("  · {0}：{1} 条" -f $profileName, $selectedItems.Count)
            $plan += [pscustomobject]@{
                Name     = [string]$profileName
                Location = [string]$locations[$profileName]
                Missing  = [object[]]$selectedItems
            }
        }

        $confirmText = "即将补入 $totalSelected 条快捷键（只追加，不修改已有快捷键）：`r`n`r`n" + ($planLines -join "`r`n")
        $confirmText += "`r`n`r`n写入前会自动备份原 keybindings.json。`r`n确认开始补入吗？"
        $answer = [System.Windows.Forms.MessageBox]::Show(
            $dialog,
            $confirmText,
            '确认补入',
            [System.Windows.Forms.MessageBoxButtons]::YesNo,
            [System.Windows.Forms.MessageBoxIcon]::Question,
            [System.Windows.Forms.MessageBoxDefaultButton]::Button2
        )
        if ($answer -ne [System.Windows.Forms.DialogResult]::Yes) { return }

        try {
            $applyResult = Invoke-ProfileSyncKeybindingsApply -UserDataDir $resolvedUserDataDir -Plan $plan
        } catch {
            [void][System.Windows.Forms.MessageBox]::Show(
                $dialog,
                "补快捷键时出错：`r`n`r`n$($_.Exception.Message)",
                '快捷键补缺',
                [System.Windows.Forms.MessageBoxButtons]::OK,
                [System.Windows.Forms.MessageBoxIcon]::Warning
            )
            return
        }

        $failedProfiles = @($applyResult.Profiles | Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_.Error) })
        $resultLines = @()
        if ($applyResult.AddedCount -gt 0) {
            $resultLines += "已补入 $($applyResult.AddedCount) 条快捷键："
            foreach ($addedProfile in @($applyResult.Profiles | Where-Object { $_.AddedCount -gt 0 })) {
                $resultLines += ("  · {0}：{1} 条" -f $addedProfile.Name, $addedProfile.AddedCount)
            }
        } else {
            $resultLines += '没有新增快捷键。'
        }
        if ($applyResult.AlreadyCount -gt 0) { $resultLines += "已存在（未重复添加）：$($applyResult.AlreadyCount) 条。" }
        if ($applyResult.ConflictCount -gt 0) { $resultLines += "按键已被占用（已跳过）：$($applyResult.ConflictCount) 条。" }
        if ($applyResult.AddedCount -gt 0 -and $failedProfiles.Count -eq 0) {
            $resultLines += '原有快捷键和注释没有被修改。'
        }
        if ($failedProfiles.Count -gt 0) {
            $resultLines += ''
            $resultLines += '以下 Profile 未能补入：'
            foreach ($failedProfile in $failedProfiles) {
                $resultLines += "$($failedProfile.Name)：$($failedProfile.Error)"
            }
        }
        if (-not [string]::IsNullOrWhiteSpace($applyResult.BackupRoot)) {
            $resultLines += ''
            $resultLines += "原文件备份在：`r`n$($applyResult.BackupRoot)"
        }

        if ($applyResult.Success) {
            $resultTitle = '快捷键补缺完成'
            $resultIcon = [System.Windows.Forms.MessageBoxIcon]::Information
        } else {
            $resultTitle = '快捷键补缺未完全成功'
            $resultIcon = [System.Windows.Forms.MessageBoxIcon]::Warning
        }
        [void][System.Windows.Forms.MessageBox]::Show(
            $dialog,
            ($resultLines -join "`r`n"),
            $resultTitle,
            [System.Windows.Forms.MessageBoxButtons]::OK,
            $resultIcon
        )
        $dialog.DialogResult = [System.Windows.Forms.DialogResult]::OK
        $dialog.Close()
    })

    [void]$dialog.ShowDialog($script:Ui.Form)
    $dialog.Dispose()
}

function Initialize-ProfileSyncUi {
    $ui = $script:Ui
    $pal = $script:Palette

    $form = [System.Windows.Forms.Form]::new()
    $form.Text = 'VS Code Profile 扩展同步'
    $form.ClientSize = [System.Drawing.Size]::new(1024, 680)
    $form.MinimumSize = [System.Drawing.Size]::new(920, 640)
    $form.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
    $form.BackColor = $pal.Background
    $form.Font = New-ProfileSyncUiFont -Size 9.5
    $form.KeyPreview = $true
    $ui.Form = $form

    $root = [System.Windows.Forms.TableLayoutPanel]::new()
    $root.Dock = [System.Windows.Forms.DockStyle]::Fill
    $root.ColumnCount = 1
    $root.RowCount = 3
    $root.BackColor = $pal.Background
    $root.Margin = [System.Windows.Forms.Padding]::new(0)
    $null = $root.ColumnStyles.Add([System.Windows.Forms.ColumnStyle]::new([System.Windows.Forms.SizeType]::Percent, 100))
    $null = $root.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Absolute, 112))
    $null = $root.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Percent, 100))
    $null = $root.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Absolute, 88))
    $form.Controls.Add($root)

    # ── Header ──────────────────────────────────────────
    $header = [System.Windows.Forms.Panel]::new()
    $header.Dock = [System.Windows.Forms.DockStyle]::Fill
    $header.Margin = [System.Windows.Forms.Padding]::new(0)
    $header.BackColor = $pal.Surface
    $root.Controls.Add($header, 0, 0)

    $title = New-ProfileSyncLabel -Text 'VS Code Profile 扩展同步' -Size 19 -Bold -Color $pal.Ink
    $title.Location = [System.Drawing.Point]::new(30, 20)
    $header.Controls.Add($title)

    $subtitle = New-ProfileSyncLabel -Text '把 Default Profile 已安装的扩展补到所选的用户自建 Profile · 只补缺失，不删额外扩展' -Size 9.5 -Color $pal.Muted
    $subtitle.Location = [System.Drawing.Point]::new(32, 62)
    $header.Controls.Add($subtitle)

    $headerRule = [System.Windows.Forms.Panel]::new()
    $headerRule.Dock = [System.Windows.Forms.DockStyle]::Bottom
    $headerRule.Height = 1
    $headerRule.BackColor = $pal.Border
    $header.Controls.Add($headerRule)

    # ── Content ─────────────────────────────────────────
    $content = [System.Windows.Forms.Panel]::new()
    $content.Dock = [System.Windows.Forms.DockStyle]::Fill
    $content.Margin = [System.Windows.Forms.Padding]::new(0)
    $content.BackColor = $pal.Background
    $content.Padding = [System.Windows.Forms.Padding]::new(28, 16, 28, 10)
    $root.Controls.Add($content, 0, 1)

    $contentLayout = [System.Windows.Forms.TableLayoutPanel]::new()
    $contentLayout.Dock = [System.Windows.Forms.DockStyle]::Fill
    $contentLayout.ColumnCount = 1
    $contentLayout.RowCount = 2
    $contentLayout.Margin = [System.Windows.Forms.Padding]::new(0)
    $contentLayout.BackColor = $pal.Background
    $null = $contentLayout.ColumnStyles.Add([System.Windows.Forms.ColumnStyle]::new([System.Windows.Forms.SizeType]::Percent, 100))
    $null = $contentLayout.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Absolute, 40))
    $null = $contentLayout.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Percent, 100))
    $content.Controls.Add($contentLayout)

    $toolbar = [System.Windows.Forms.Panel]::new()
    $toolbar.Dock = [System.Windows.Forms.DockStyle]::Fill
    $toolbar.Margin = [System.Windows.Forms.Padding]::new(0)
    $toolbar.BackColor = $pal.Background
    $contentLayout.Controls.Add($toolbar, 0, 0)

    $summaryLabel = New-ProfileSyncLabel -Text '正在读取 Default Profile 与自建 Profile…' -Size 10.5 -Color $pal.Ink
    $summaryLabel.Location = [System.Drawing.Point]::new(0, 8)
    $toolbar.Controls.Add($summaryLabel)

    $toolbarRight = [System.Windows.Forms.FlowLayoutPanel]::new()
    $toolbarRight.Dock = [System.Windows.Forms.DockStyle]::Right
    $toolbarRight.AutoSize = $false
    $toolbarRight.Width = 350
    $toolbarRight.FlowDirection = [System.Windows.Forms.FlowDirection]::RightToLeft
    $toolbarRight.WrapContents = $false
    $toolbarRight.BackColor = $pal.Background
    $toolbarRight.Margin = [System.Windows.Forms.Padding]::new(0)
    $toolbarRight.Padding = [System.Windows.Forms.Padding]::new(0, 3, 0, 0)
    $toolbar.Controls.Add($toolbarRight)

    $refreshButton = New-ProfileSyncButton -Text '刷新列表' -Width 96
    $advancedButton = New-ProfileSyncButton -Text '高级设置' -Width 96
    $keybindingsButton = New-ProfileSyncButton -Text '快捷键补缺…' -Width 128
    $refreshButton.Margin = [System.Windows.Forms.Padding]::new(8, 0, 0, 0)
    $advancedButton.Margin = [System.Windows.Forms.Padding]::new(8, 0, 0, 0)
    $keybindingsButton.Margin = [System.Windows.Forms.Padding]::new(8, 0, 0, 0)
    $toolbarRight.Controls.Add($refreshButton)
    $toolbarRight.Controls.Add($advancedButton)
    $toolbarRight.Controls.Add($keybindingsButton)

    $split = [System.Windows.Forms.SplitContainer]::new()
    $split.Orientation = [System.Windows.Forms.Orientation]::Horizontal
    $split.Dock = [System.Windows.Forms.DockStyle]::Fill
    $split.Margin = [System.Windows.Forms.Padding]::new(0)
    $split.BackColor = $pal.Background
    $split.Size = [System.Drawing.Size]::new(1000, 500)
    $split.SplitterWidth = 10
    $split.Panel1MinSize = 160
    $split.Panel2MinSize = 130
    $split.SplitterDistance = 230
    $split.Panel1.BackColor = $pal.Background
    $split.Panel2.BackColor = $pal.Background
    $contentLayout.Controls.Add($split, 0, 1)

    $listLayout = [System.Windows.Forms.TableLayoutPanel]::new()
    $listLayout.Dock = [System.Windows.Forms.DockStyle]::Fill
    $listLayout.ColumnCount = 1
    $listLayout.RowCount = 2
    $listLayout.Margin = [System.Windows.Forms.Padding]::new(0)
    $listLayout.BackColor = $pal.Background
    $null = $listLayout.ColumnStyles.Add([System.Windows.Forms.ColumnStyle]::new([System.Windows.Forms.SizeType]::Percent, 100))
    $null = $listLayout.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Absolute, 36))
    $null = $listLayout.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Percent, 100))
    $split.Panel1.Controls.Add($listLayout)

    $listHeader = [System.Windows.Forms.Panel]::new()
    $listHeader.Dock = [System.Windows.Forms.DockStyle]::Fill
    $listHeader.Margin = [System.Windows.Forms.Padding]::new(0)
    $listHeader.BackColor = $pal.Background
    $listLayout.Controls.Add($listHeader, 0, 0)

    $listTitle = New-ProfileSyncLabel -Text '选择要同步的 Profile' -Size 10.5 -Bold -Color $pal.Ink
    $listTitle.Location = [System.Drawing.Point]::new(0, 5)
    $listHeader.Controls.Add($listTitle)

    $selectionFlow = [System.Windows.Forms.FlowLayoutPanel]::new()
    $selectionFlow.Dock = [System.Windows.Forms.DockStyle]::Right
    $selectionFlow.AutoSize = $false
    $selectionFlow.Width = 196
    $selectionFlow.FlowDirection = [System.Windows.Forms.FlowDirection]::RightToLeft
    $selectionFlow.WrapContents = $false
    $selectionFlow.BackColor = $pal.Background
    $selectionFlow.Margin = [System.Windows.Forms.Padding]::new(0)
    $selectionFlow.Padding = [System.Windows.Forms.Padding]::new(0, 7, 0, 0)
    $listHeader.Controls.Add($selectionFlow)

    $selectMissingLink = New-ProfileSyncLink -Text '选择有缺失的'
    $clearSelectionLink = New-ProfileSyncLink -Text '清除选择'
    $selectionFlow.Controls.Add($selectMissingLink)
    $selectionFlow.Controls.Add($clearSelectionLink)

    $grid = [System.Windows.Forms.DataGridView]::new()
    $grid.Dock = [System.Windows.Forms.DockStyle]::Fill
    $grid.Margin = [System.Windows.Forms.Padding]::new(0)
    $grid.BackgroundColor = $pal.Surface
    $grid.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
    $grid.CellBorderStyle = [System.Windows.Forms.DataGridViewCellBorderStyle]::SingleHorizontal
    $grid.RowHeadersVisible = $false
    $grid.AllowUserToAddRows = $false
    $grid.AllowUserToDeleteRows = $false
    $grid.AllowUserToResizeRows = $false
    $grid.AllowUserToResizeColumns = $false
    $grid.AutoSizeRowsMode = [System.Windows.Forms.DataGridViewAutoSizeRowsMode]::None
    $grid.RowTemplate.Height = 36
    $grid.ColumnHeadersHeight = 38
    $grid.ColumnHeadersHeightSizeMode = [System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode]::DisableResizing
    $grid.EnableHeadersVisualStyles = $false
    $grid.ColumnHeadersBorderStyle = [System.Windows.Forms.DataGridViewHeaderBorderStyle]::Single
    $grid.SelectionMode = [System.Windows.Forms.DataGridViewSelectionMode]::FullRowSelect
    $grid.MultiSelect = $false
    $grid.ReadOnly = $false
    $grid.ColumnHeadersDefaultCellStyle.BackColor = $pal.RowDone
    $grid.ColumnHeadersDefaultCellStyle.ForeColor = $pal.Secondary
    $grid.ColumnHeadersDefaultCellStyle.Font = New-ProfileSyncUiFont -Size 9 -Bold
    $grid.ColumnHeadersDefaultCellStyle.Padding = [System.Windows.Forms.Padding]::new(8, 0, 8, 0)
    $grid.DefaultCellStyle.BackColor = $pal.Surface
    $grid.DefaultCellStyle.ForeColor = $pal.Ink
    $grid.DefaultCellStyle.SelectionBackColor = $pal.AccentSoft
    $grid.DefaultCellStyle.SelectionForeColor = $pal.Ink
    $grid.DefaultCellStyle.Padding = [System.Windows.Forms.Padding]::new(6, 0, 6, 0)
    $grid.DefaultCellStyle.Font = New-ProfileSyncUiFont -Size 9.5
    $grid.AccessibleName = 'Profile 列表'

    $colSelect = [System.Windows.Forms.DataGridViewCheckBoxColumn]::new()
    $colSelect.Name = 'Select'
    $colSelect.HeaderText = ''
    $colSelect.Width = 48
    $colSelect.ReadOnly = $false
    $colSelect.SortMode = [System.Windows.Forms.DataGridViewColumnSortMode]::NotSortable
    $colSelect.Resizable = [System.Windows.Forms.DataGridViewTriState]::False
    $colSelect.ToolTipText = '勾选要同步的 Profile'
    $colSelect.DefaultCellStyle.Padding = [System.Windows.Forms.Padding]::new(12, 0, 0, 0)
    $null = $grid.Columns.Add($colSelect)

    $colName = [System.Windows.Forms.DataGridViewTextBoxColumn]::new()
    $colName.Name = 'ProfileName'
    $colName.HeaderText = 'Profile'
    $colName.AutoSizeMode = [System.Windows.Forms.DataGridViewAutoSizeColumnMode]::Fill
    $colName.FillWeight = 160
    $colName.MinimumWidth = 120
    $colName.ReadOnly = $true
    $colName.SortMode = [System.Windows.Forms.DataGridViewColumnSortMode]::NotSortable
    $null = $grid.Columns.Add($colName)

    $colInstalled = [System.Windows.Forms.DataGridViewTextBoxColumn]::new()
    $colInstalled.Name = 'InstalledCount'
    $colInstalled.HeaderText = '已安装'
    $colInstalled.Width = 90
    $colInstalled.ReadOnly = $true
    $colInstalled.SortMode = [System.Windows.Forms.DataGridViewColumnSortMode]::NotSortable
    $colInstalled.DefaultCellStyle.Alignment = [System.Windows.Forms.DataGridViewContentAlignment]::MiddleCenter
    $colInstalled.HeaderCell.Style.Alignment = [System.Windows.Forms.DataGridViewContentAlignment]::MiddleCenter
    $null = $grid.Columns.Add($colInstalled)

    $colMissing = [System.Windows.Forms.DataGridViewTextBoxColumn]::new()
    $colMissing.Name = 'MissingCount'
    $colMissing.HeaderText = '缺少'
    $colMissing.Width = 82
    $colMissing.ReadOnly = $true
    $colMissing.SortMode = [System.Windows.Forms.DataGridViewColumnSortMode]::NotSortable
    $colMissing.DefaultCellStyle.Alignment = [System.Windows.Forms.DataGridViewContentAlignment]::MiddleCenter
    $colMissing.HeaderCell.Style.Alignment = [System.Windows.Forms.DataGridViewContentAlignment]::MiddleCenter
    $colMissing.ToolTipText = 'Default 中有、该 Profile 中没有的扩展数量'
    $null = $grid.Columns.Add($colMissing)

    $colStatus = [System.Windows.Forms.DataGridViewTextBoxColumn]::new()
    $colStatus.Name = 'StatusText'
    $colStatus.HeaderText = '状态'
    $colStatus.AutoSizeMode = [System.Windows.Forms.DataGridViewAutoSizeColumnMode]::Fill
    $colStatus.FillWeight = 130
    $colStatus.MinimumWidth = 110
    $colStatus.ReadOnly = $true
    $colStatus.SortMode = [System.Windows.Forms.DataGridViewColumnSortMode]::NotSortable
    $null = $grid.Columns.Add($colStatus)
    $listLayout.Controls.Add($grid, 0, 1)

    $detailsCard = [System.Windows.Forms.Panel]::new()
    $detailsCard.Dock = [System.Windows.Forms.DockStyle]::Fill
    $detailsCard.Margin = [System.Windows.Forms.Padding]::new(0)
    $detailsCard.BackColor = $pal.Surface
    $detailsCard.Padding = [System.Windows.Forms.Padding]::new(16, 8, 16, 10)
    $detailsCard.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
    $split.Panel2.Controls.Add($detailsCard)

    $detailLayout = [System.Windows.Forms.TableLayoutPanel]::new()
    $detailLayout.Dock = [System.Windows.Forms.DockStyle]::Fill
    $detailLayout.ColumnCount = 1
    $detailLayout.RowCount = 2
    $detailLayout.Margin = [System.Windows.Forms.Padding]::new(0)
    $detailLayout.BackColor = $pal.Surface
    $null = $detailLayout.ColumnStyles.Add([System.Windows.Forms.ColumnStyle]::new([System.Windows.Forms.SizeType]::Percent, 100))
    $null = $detailLayout.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Absolute, 28))
    $null = $detailLayout.RowStyles.Add([System.Windows.Forms.RowStyle]::new([System.Windows.Forms.SizeType]::Percent, 100))
    $detailsCard.Controls.Add($detailLayout)

    $detailHeader = [System.Windows.Forms.Panel]::new()
    $detailHeader.Dock = [System.Windows.Forms.DockStyle]::Fill
    $detailHeader.Margin = [System.Windows.Forms.Padding]::new(0)
    $detailHeader.BackColor = $pal.Surface
    $detailLayout.Controls.Add($detailHeader, 0, 0)

    $detailTitle = New-ProfileSyncLabel -Text '缺失扩展预览' -Size 10 -Bold -Color $pal.Ink
    $detailTitle.Location = [System.Drawing.Point]::new(0, 1)
    $detailHeader.Controls.Add($detailTitle)

    $detailHint = New-ProfileSyncLabel -Text '只读' -Size 8.5 -Color $pal.Muted
    $detailHint.Location = [System.Drawing.Point]::new(104, 3)
    $detailHeader.Controls.Add($detailHint)

    $detailsBox = [System.Windows.Forms.TextBox]::new()
    $detailsBox.Dock = [System.Windows.Forms.DockStyle]::Fill
    $detailsBox.Margin = [System.Windows.Forms.Padding]::new(0, 2, 0, 0)
    $detailsBox.Multiline = $true
    $detailsBox.ReadOnly = $true
    $detailsBox.BorderStyle = [System.Windows.Forms.BorderStyle]::None
    $detailsBox.BackColor = $pal.Surface
    $detailsBox.ForeColor = $pal.Muted
    $detailsBox.Font = [System.Drawing.Font]::new('Consolas', 9.75)
    $detailsBox.ScrollBars = [System.Windows.Forms.ScrollBars]::Vertical
    $detailsBox.WordWrap = $false
    $detailsBox.TabStop = $false
    $detailsBox.Text = '正在读取 Profile 数据，请稍候…'
    $detailsBox.AccessibleName = '缺失扩展预览'
    $detailLayout.Controls.Add($detailsBox, 0, 1)

    # ── Footer ──────────────────────────────────────────
    $footerHost = [System.Windows.Forms.Panel]::new()
    $footerHost.Dock = [System.Windows.Forms.DockStyle]::Fill
    $footerHost.Margin = [System.Windows.Forms.Padding]::new(0)
    $footerHost.BackColor = $pal.Border
    $footerHost.Padding = [System.Windows.Forms.Padding]::new(0, 1, 0, 0)
    $root.Controls.Add($footerHost, 0, 2)

    $footer = [System.Windows.Forms.Panel]::new()
    $footer.Dock = [System.Windows.Forms.DockStyle]::Fill
    $footer.Margin = [System.Windows.Forms.Padding]::new(0)
    $footer.BackColor = $pal.Surface
    $footerHost.Controls.Add($footer)

    $statusLabel = New-ProfileSyncLabel -Text '正在准备…' -Size 9.5 -Color $pal.Muted
    $statusLabel.AutoSize = $false
    $statusLabel.AutoEllipsis = $true
    $statusLabel.Location = [System.Drawing.Point]::new(28, 15)
    $statusLabel.Size = [System.Drawing.Size]::new(480, 22)
    $statusLabel.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft
    $footer.Controls.Add($statusLabel)

    $progressBar = [System.Windows.Forms.ProgressBar]::new()
    $progressBar.Location = [System.Drawing.Point]::new(28, 46)
    $progressBar.Size = [System.Drawing.Size]::new(480, 9)
    $progressBar.Style = [System.Windows.Forms.ProgressBarStyle]::Continuous
    $progressBar.Visible = $false
    $footer.Controls.Add($progressBar)

    $footerFlow = [System.Windows.Forms.FlowLayoutPanel]::new()
    $footerFlow.Dock = [System.Windows.Forms.DockStyle]::Right
    $footerFlow.Width = 400
    $footerFlow.FlowDirection = [System.Windows.Forms.FlowDirection]::RightToLeft
    $footerFlow.WrapContents = $false
    $footerFlow.BackColor = $pal.Surface
    $footerFlow.Padding = [System.Windows.Forms.Padding]::new(0, 24, 24, 0)
    $footerFlow.Margin = [System.Windows.Forms.Padding]::new(0)
    $footer.Controls.Add($footerFlow)

    $syncButton = New-ProfileSyncButton -Text '同步所选…' -Width 166 -Kind Primary
    $syncButton.Margin = [System.Windows.Forms.Padding]::new(8, 0, 0, 0)
    $syncButton.Enabled = $false
    $stopButton = New-ProfileSyncButton -Text '停止' -Width 78
    $stopButton.Margin = [System.Windows.Forms.Padding]::new(8, 0, 0, 0)
    $stopButton.Visible = $false
    $closeButton = New-ProfileSyncButton -Text '关闭' -Width 86
    $closeButton.Margin = [System.Windows.Forms.Padding]::new(8, 0, 0, 0)
    $footerFlow.Controls.Add($syncButton)
    $footerFlow.Controls.Add($stopButton)
    $footerFlow.Controls.Add($closeButton)

    $ui.Form = $form
    $ui.Title = $title
    $ui.Subtitle = $subtitle
    $ui.SummaryLabel = $summaryLabel
    $ui.RefreshButton = $refreshButton
    $ui.AdvancedButton = $advancedButton
    $ui.KeybindingsButton = $keybindingsButton
    $ui.Grid = $grid
    $ui.SelectMissingLink = $selectMissingLink
    $ui.ClearSelectionLink = $clearSelectionLink
    $ui.DetailsBox = $detailsBox
    $ui.StatusLabel = $statusLabel
    $ui.ProgressBar = $progressBar
    $ui.SyncButton = $syncButton
    $ui.StopButton = $stopButton
    $ui.CloseButton = $closeButton
    Set-ProfileSyncButtonStyle -Button $syncButton -Enabled $false -Kind Primary

    # ── Events ──────────────────────────────────────────
    $grid.Add_CurrentCellDirtyStateChanged({
        if ($script:Ui.Grid.IsCurrentCellDirty) {
            [void]$script:Ui.Grid.CommitEdit([System.Windows.Forms.DataGridViewDataErrorContexts]::Commit)
        }
    })
    $grid.Add_CellValueChanged({
        param($sender, $eventArgs)
        if ($script:App.SuppressSelectionEvents) { return }
        if ($eventArgs.RowIndex -ge 0 -and $eventArgs.ColumnIndex -eq 0) {
            Update-ProfileSyncSelectionUi
        }
    })

    $selectMissingLink.Add_Click({
        if ($script:App.Busy -or $null -eq $script:App.Snapshot) { return }
        $script:App.SuppressSelectionEvents = $true
        try {
            foreach ($row in $script:Ui.Grid.Rows) {
                $profile = Find-ProfileSyncProfile -Name ([string]$row.Tag)
                if ($null -ne $profile -and @($profile.Missing).Count -gt 0) {
                    $row.Cells[0].Value = $true
                }
            }
        } finally {
            $script:App.SuppressSelectionEvents = $false
        }
        Update-ProfileSyncSelectionUi
    })
    $clearSelectionLink.Add_Click({
        if ($script:App.Busy) { return }
        $script:App.SuppressSelectionEvents = $true
        try {
            foreach ($row in $script:Ui.Grid.Rows) { $row.Cells[0].Value = $false }
        } finally {
            $script:App.SuppressSelectionEvents = $false
        }
        Update-ProfileSyncSelectionUi
    })
    $refreshButton.Add_Click({ Start-ProfileSyncScan })
    $advancedButton.Add_Click({ Show-ProfileSyncSettingsDialog })
    $keybindingsButton.Add_Click({ Show-ProfileSyncKeybindingsDialog })
    $syncButton.Add_Click({ Start-ProfileSyncSelected })
    $stopButton.Add_Click({ Request-ProfileSyncStop })
    $closeButton.Add_Click({ $script:Ui.Form.Close() })

    $script:Timer.Add_Tick({ Invoke-ProfileSyncWorkerPoll })

    $form.Add_Shown({ Start-ProfileSyncScan })
    $form.Add_FormClosing({
        param($sender, $eventArgs)
        if ($script:App.Busy -and -not $script:App.AllowClose) {
            $eventArgs.Cancel = $true
            if ($script:App.BusyMode -eq 'Sync') {
                $reply = [System.Windows.Forms.MessageBox]::Show(
                    $sender,
                    "同步正在进行中。要停止同步并退出吗？`r`n`r`n当前正在安装的扩展会先完成，已完成的安装不会回退。",
                    '正在同步',
                    [System.Windows.Forms.MessageBoxButtons]::YesNo,
                    [System.Windows.Forms.MessageBoxIcon]::Question,
                    [System.Windows.Forms.MessageBoxDefaultButton]::Button2
                )
                if ($reply -eq [System.Windows.Forms.DialogResult]::Yes) {
                    $script:App.CloseAfterJob = $true
                    Request-ProfileSyncStop
                }
            } else {
                [void][System.Windows.Forms.MessageBox]::Show($sender, '正在读取 Profile 列表，请稍候再关闭窗口。', '请稍候', [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
            }
        }
    })
}

Initialize-ProfileSyncUi

if ($SmokeTest) {
    [void]$script:Ui.Form.Handle
    Write-Output 'UI_SMOKE_OK'
    $script:Ui.Form.Dispose()
    exit 0
}

[void][System.Windows.Forms.Application]::Run($script:Ui.Form)
