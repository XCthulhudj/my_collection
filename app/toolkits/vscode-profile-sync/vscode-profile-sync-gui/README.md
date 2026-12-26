# VS Code Profile 扩展同步 · GUI 版

窗口版 VS Code Profile 补缺工具。扩展只补 Default 已有而目标缺少的；快捷键只补 Default 的 `keybindings.json` 中目标缺少的规则。都不会覆盖或删除目标已有内容，也不改 settings、代码片段等。

无需安装 Python、Node 或额外的运行库。`vscode-profile-sync-gui.exe` 是单文件 .NET Framework 4.x 启动器（Windows 自带），内嵌脚本并调用 Windows 自带的 Windows PowerShell 5.1 + WinForms；解压即用。同目录的 `.cmd` / `.ps1` 是可见控制台的备用入口。

![GUI 界面预览（模拟数据）](preview.png)

## 直接使用

1. 打开解压后的 `vscode-profile-sync-gui` 目录，双击 **`vscode-profile-sync-gui.exe`**。
2. 窗口会读取 Default Profile 和所有用户自建 Profile，并显示每个 Profile 的「已安装 / 缺少 / 状态」。
3. 勾选要同步的 Profile（可多选），或点 **「选择有缺失的」**。下方「缺失扩展预览」会列出将要补装的扩展 ID。
4. 点 **「同步所选（N）…」**，在确认框里核对要安装的 Profile 和数量，然后选择「是」。
5. 窗口显示 `[序号/总数] Profile → 扩展` 的进度。完成后会重新读取状态并提示结果；仍缺失的会留在列表里，可再次同步重试。
6. 同步进行中可点 **「停止」**：当前正在安装的扩展会先完成，之后不再开始新的安装；已安装的不会回退。
7. 「刷新列表」会重新读取 Profile 状态，并尽量保留你已勾选且仍有缺失的 Profile。

也可以带参数运行 EXE 或脚本：

```powershell
& .\vscode-profile-sync-gui.exe -CodeCommand code-insiders
& .\vscode-profile-sync-gui.ps1
& .\vscode-profile-sync-gui.ps1 -CodeCommand code-insiders
```

## 快捷键补缺

主窗口右上角有 **「快捷键补缺…」** 按钮，进入快捷键补缺窗口：

1. 窗口会对比 Default Profile 的 `keybindings.json` 和各用户自建 Profile 的 `keybindings.json`。
2. 清单按 **目标 Profile / 快捷键 / 命令 / 条件 / 备注** 分列显示；点击每行左侧方框勾选（默认全部不勾选），也可以点「全选可补项」或「全部取消」。`条件 / 备注` 列会原样显示 `when` 条件，并标出「带参数」「移除规则」等备注。
3. 下方 **「已跳过 / 无法读取（请留意）」** 区会用完整句子说明：哪条默认快捷键因为目标里已用同一个按键而没有补入，以及哪个 Profile 的 `keybindings.json` 无法读取（不会修改它）。
4. 点 **「补入所选…」** 并确认，只把这批勾选的规则追加到对应目标文件；完成后会按 Profile 列出新增条数。

![快捷键补缺窗口（模拟数据）](keybindings-preview.png)

规则：

- **只追加缺失**：只有目标完全没有的快捷键规则才会列为可补。目标已有相同规则会跳过；同一按键在目标里已有别的命令（即使 `when` 不同）视为按键被占用并跳过，不覆盖、不删除。
- **保留注释/格式**：只把新条目追加到数组末尾，目标原有内容（含注释）保持原样。
- **写入前备份**：目标 `keybindings.json` 已存在时，备份到 `User\profile-sync-backups\<时间戳>\<profile-location>\keybindings.json`；文件不存在则新建。
- **写入后复核**：重新解析目标 `keybindings.json`，确认新增规则存在；失败会报告。
- 如果目标文件在读取后被修改，会取消该 Profile 的写入并提示重新打开快捷键补缺。

快捷键补缺只处理 `keybindings.json`，暂不做 settings、snippets、tasks 等。

## 界面说明

- **源：** 固定为 Default Profile；顶部会显示 Default 扩展数、自建 Profile 数和缺失合计。
- **Profile 列表：** 「已安装」是该 Profile 当前扩展总数；「缺少」是 Default 中有而该 Profile 没有的数量；缺失为 0 的行会灰底并显示「已包含全部」。
- **缺失扩展预览：** 只读，不会执行安装；每勾选/取消一个 Profile 立即更新。
- **同步所选：** 只有确实有缺失项时才可点击；确认框默认焦点是「否」。
- **停止：** 仅同步期间出现；点击后可能还需等当前扩展命令结束。
- **高级设置：** 可修改「VS Code 命令行」和「User 数据目录」，仅在自动定位失败或 VS Code Insiders/特殊安装位置时需要。
  - 默认命令为 `code`；Insiders 可填 `code-insiders`，也可填 `code.cmd` 的完整路径。
  - `User 数据目录` 留空时会按命令自动定位；特殊安装位置可填 `...\Code\User` 目录。
  - 「恢复默认」把命令行恢复为 `code`、数据目录清空（仍需点「确定」才会保存并重新读取）。

## 与终端版相同的边界

- **单向补缺**：只从 Default Profile 同步到选中的自建 Profile；不反向删除或修改 Default。
- **不卸载/不覆盖**：扩展补缺不卸载目标已有扩展；快捷键补缺只追加缺失规则，不覆盖或删除已有快捷键；不改设置、代码片段。
- **只列用户自建 Profile**：排除 Default 和 `builtin/` 内置 Profile（如 Agents）。
- **安装后复核**：每个 Profile 重新执行 `--list-extensions` 核对；即使安装命令退出码为 0，只要扩展仍缺失也会报告为失败。
- **只处理本机扩展**：WSL、SSH、Dev Container 等远程窗口的扩展不在 `code --list-extensions` 列表中，需分别在远程环境管理。
- 安装时用扩展 ID，不指定旧版本；安装过程由 VS Code CLI 联网访问 Marketplace。
- 稳定版与 Insiders 数据分开；通过「高级设置」切换命令即可。

## 文件

```text
vscode-profile-sync-gui/
├── vscode-profile-sync-gui.exe   # 双击入口（EXE，无控制台）
├── vscode-profile-sync-gui.cmd   # 备用入口（隐藏控制台）
├── vscode-profile-sync-gui.ps1   # WinForms 窗口与交互
├── profile-sync-worker.ps1       # 后台扫描、安装、复核进程
├── profile-sync-core.ps1         # 共享核心逻辑（必须与主程序放在一起）
├── keybindings-preview.png       # 快捷键补缺窗口截图（模拟数据）
├── preview.png
└── README.md
```

EXE 已内嵌上述脚本，可单独拷走运行。运行时它会把脚本释放到 `%TEMP%\vscode-profile-sync-<随机>` 并调用 Windows PowerShell，窗口关闭后清理临时目录。EXE 未做代码签名，首次运行如被 SmartScreen 提示，请先确认文件来源并核对 `dist/SHA256SUMS.txt`。

## 常见问题

- **窗口提示找不到 VS Code 命令行**：打开「高级设置」填入 `code.cmd` 的完整路径，或确认 `code` 在 PATH 中。
- **解压后找不到程序**：GUI 的直接入口是 `vscode-profile-sync-gui.exe`；`.cmd` 是同功能备用入口，不是唯一的启动方式。
- **提示找不到 Profile 数据**：确认已经启动过 VS Code 并创建过命名 Profile；特殊安装位置在「高级设置」的 User 数据目录里指定。
- **使用 VS Code Insiders**：在「高级设置」把命令行改为 `code-insiders`，点「确定」后会重新读取。
- **点了停止但窗口还没马上结束**：当前正在安装的单个扩展会先完成，进度只会在那之后停止。
- **同步中有失败项**：查看完成提示里的失败清单；窗口已重新读取状态，未补齐的扩展仍在缺失列表中，可再次同步。

同步过程中关闭窗口会先确认：只有选择停止并退出后才会在当前扩展安装完成后关闭；已完成的安装不会回退。
