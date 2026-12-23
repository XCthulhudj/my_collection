# 2026-12-19 Todo Tree 找不到 ripgrep 修复

- 时间 / 会话：2026-12-19
- 目标：修 Todo Tree 报错 "Failed to find vscode-ripgrep - please install ripgrep manually and set 'todo-tree.ripgrep' to point to the executable"
- 状态：已完成
- 分支 / 环境：`main`；Windows；VS Code 安装目录 `D:\App\Microsoft VS Code`

## 做了什么

| 文件 | 变更 | 原因 |
|---|---|---|
| `.vscode/settings.json` | 新增 `"todo-tree.ripgrep.ripgrep": "D:/App/Microsoft VS Code/69047191fc/resources/app/node_modules.asar.unpacked/@vscode/ripgrep-universal/bin/win32-x64/rg.exe"` | 让 Todo Tree 直接用 VS Code 自带的 rg.exe |

## 原因

- Todo Tree 0.0.226 会去 VS Code 的 appRoot 下找 `node_modules/vscode-ripgrep/bin/`、`node_modules/@vscode/ripgrep/bin/` 等旧路径；
- 本机新版 VS Code 把 ripgrep 放到了 `node_modules.asar.unpacked/@vscode/ripgrep-universal/bin/win32-x64/rg.exe`，所以扩展找不到；
- 用 `todo-tree.ripgrep.ripgrep` 指到实际路径即可。

## 验证

| 检查项 | 命令 / 方法 | 结果 |
|---|---|---|
| rg 可执行 | `rg.exe --version` | `ripgrep 15.0.0`，退出码 0 |
| 旧扩展查找路径 | 在 `dist/extension.js` 中搜索 `vscode-ripgrep` | 确认只检查旧路径（含 `@vscode/ripgrep`） |
| 实际 VS Code 内置路径 | 遍历 `D:\App\Microsoft VS Code` 下 `rg.exe` | 找到 `@vscode/ripgrep-universal/.../rg.exe` |

## 关键决策与参数

- 只改了工作区 `.vscode/settings.json`，没改仓库外的用户 settings.json。
- 该路径含 VS Code 版本目录 `69047191fc`，VS Code 升级后可能变；若再报错，按新路径更新该设置，或装一份独立的 ripgrep（如 `winget install BurntSushi.ripgrep.MSVC`）并把设置指向 `rg.exe`。
- 想在所有工作区生效，把同一行加进用户 settings.json（仓库外的 `%APPDATA%\Code\User\settings.json`，需用户自己或授权后改）。

## 遗留与下一步

- VS Code 重启/重载窗口后 Todo Tree 即可工作。
