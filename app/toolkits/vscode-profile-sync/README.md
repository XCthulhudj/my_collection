# VS Code Profile 扩展同步（vscode-profile-sync）

[← 返回工具箱](../README.md)

把 **Default Profile** 里已经安装的扩展补到其他自定义 Profile；快捷键也可以按同样的「只补缺」方式追加。

- **扩展补缺**：只安装目标 Profile 缺少的扩展，不卸载目标已有的额外扩展，也不改设置、快捷键或代码片段。
- **快捷键补缺**：把 Default Profile 的 `keybindings.json` 中目标没有的规则追加到目标 Profile 的 `keybindings.json`。目标已有相同规则会跳过；同一按键在目标里已有别的规则（无论 command/when 是否相同）视为按键已被占用并跳过，不覆盖、不删除目标已有快捷键。写入前备份原文件，写入后重新解析复核。
- 运行时不需要 Python / Node，只用 Windows 自带的 PowerShell 和 .NET Framework 启动器。

两个版本功能相同，按习惯选一个：

| 版本 | 入口 | 说明 |
|---|---|---|
| GUI 版 | [vscode-profile-sync-gui/README.md](vscode-profile-sync-gui/README.md) | 双击 `vscode-profile-sync-gui.exe`；窗口勾选 Profile、预览缺失、显示进度，可停止 |
| 终端版 | [vscode-profile-sync-terminal/README.md](vscode-profile-sync-terminal/README.md) | 双击 `vscode-profile-sync.exe`；菜单 / 命令行，支持 `-Preview`、`-AllProfiles`、`-Keybindings` 等参数 |

**快捷键补缺的入口：**

- GUI：主窗口右上角点 **「快捷键补缺…」**，在窗口里逐条勾选缺失快捷键，再点 **「补入所选…」**。
- 终端：用 `-Keybindings` 进入快捷键补缺模式；不加这个参数时仍是原来的扩展补缺。

```powershell
# 只看快捷键缺什么（不写文件）
.\vscode-profile-sync.ps1 -Keybindings -AllProfiles -Preview

# 给指定 Profile 补快捷键（会先询问确认）
.\vscode-profile-sync.ps1 -Keybindings -TargetProfile "esp","ST"
```

- 只处理本机扩展（`code --list-extensions`）；WSL / SSH / Dev Container 里的远程扩展要单独管理。
- 安装扩展时需要联网访问 Marketplace；快捷键补缺只读写本地 `keybindings.json`。
- 快捷键补缺会保留目标文件原有的注释和格式，只追加缺失规则；原文件备份到 `User\profile-sync-backups\<时间戳>\<profile-location>\keybindings.json`。
- 目前只做扩展补缺和快捷键补缺；settings、代码片段、任务等暂不处理。
