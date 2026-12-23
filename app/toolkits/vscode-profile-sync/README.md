# VS Code Profile 扩展同步（vscode-profile-sync）

[← 返回工具箱](../README.md)

把 **Default Profile** 里已经安装的扩展补到其他自定义 Profile：只补缺失的，不卸载目标已有的额外扩展，也不改设置、快捷键或代码片段。运行时不需要 Python / Node，只用 Windows 自带的 PowerShell。

两个版本功能相同，按习惯选一个：

| 版本 | 入口 | 说明 |
|---|---|---|
| GUI 版 | [vscode-profile-sync-gui/README.md](vscode-profile-sync-gui/README.md) | 双击 `vscode-profile-sync-gui.exe`；窗口勾选 Profile、预览缺失、显示进度，可停止 |
| 终端版 | [vscode-profile-sync-terminal/README.md](vscode-profile-sync-terminal/README.md) | 双击 `vscode-profile-sync.exe`；菜单 / 命令行，支持 `-Preview`、`-AllProfiles` 等参数 |

- 只处理本机扩展（`code --list-extensions`）；WSL / SSH / Dev Container 里的远程扩展要单独管理。
- 安装扩展时需要联网访问 Marketplace。
