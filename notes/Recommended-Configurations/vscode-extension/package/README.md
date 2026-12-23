# VS Code 扩展离线安装包（package）

[← 返回 VS Code 扩展推荐](../README.md)

这里是 VS Code 扩展的 `.vsix` 离线安装包，共 **22 个**、约 **235.4 MB**（2026-12-19 从 Visual Studio Marketplace 下载）。对应 [../README.md](../README.md) 第 10 节「当前工作区实际在用的扩展」，版本与当前已装扩展一致（22 个全部已装）。

**点哪个就直接下载哪个：** 用浏览器打开 [index.html](index.html)（本地下载页，不联网），点扩展名或「下载」按钮即保存对应 `.vsix`。

## 离线安装

```powershell
# 安装单个
code --install-extension .\ms-vscode.cpptools-1.35.6-win32-x64.vsix

# 批量安装本目录全部 vsix
Get-ChildItem *.vsix | ForEach-Object { code --install-extension $_.FullName }
```

- 文件名带 `-win32-x64` 的是平台专用包（Windows x64），只能用在对应平台上；标「通用」的没有平台限制。
- `code` 不在 PATH 时，可以在 VS Code 里用「扩展 → … → 从 VSIX 安装」，或用安装目录下 `bin\code.cmd` 的完整路径。
- 离线包是下载时的版本，之后扩展有更新需重新下载。

## 索引（本目录里有哪些包）

| 文件 | 扩展 | 扩展 ID | 版本 | 平台 | 大小 | 备注 |
|---|---|---|---|---|---|---|
| [aaron-bond.better-comments-3.2.0.vsix](aaron-bond.better-comments-3.2.0.vsix) | Better Comments | `aaron-bond.better-comments` | 3.2.0 | 通用 | 0.1 MB | 已装 |
| [alefragnani.bookmarks-14.2.0.vsix](alefragnani.bookmarks-14.2.0.vsix) | Bookmarks | `alefragnani.bookmarks` | 14.2.0 | 通用 | 6.4 MB | 已装 |
| [csholmq.excel-to-markdown-table-1.4.0.vsix](csholmq.excel-to-markdown-table-1.4.0.vsix) | Excel to Markdown table | `csholmq.excel-to-markdown-table` | 1.4.0 | 通用 | 0.0 MB | 已装 |
| [editorconfig.editorconfig-0.18.2.vsix](editorconfig.editorconfig-0.18.2.vsix) | EditorConfig for VS Code | `editorconfig.editorconfig` | 0.18.2 | 通用 | 0.2 MB | 已装 |
| [gruntfuggly.todo-tree-0.0.226.vsix](gruntfuggly.todo-tree-0.0.226.vsix) | Todo Tree | `Gruntfuggly.todo-tree` | 0.0.226 | 通用 | 0.6 MB | 已装 |
| [hediet.vscode-drawio-1.24.0.vsix](hediet.vscode-drawio-1.24.0.vsix) | Draw.io Integration | `hediet.vscode-drawio` | 1.24.0 | 通用 | 50.6 MB | 已装 |
| [mathworks.language-matlab-1.3.17.vsix](mathworks.language-matlab-1.3.17.vsix) | MATLAB | `mathworks.language-matlab` | 1.3.17 | 通用 | 11.8 MB | 已装 |
| [mhutchie.git-graph-1.30.0.vsix](mhutchie.git-graph-1.30.0.vsix) | Git Graph | `mhutchie.git-graph` | 1.30.0 | 通用 | 0.3 MB | 已装 |
| [ms-python.debugpy-2026.6.0-win32-x64.vsix](ms-python.debugpy-2026.6.0-win32-x64.vsix) | Python Debugger | `ms-python.debugpy` | 2026.6.0 | win32-x64 | 7.7 MB | 已装 |
| [ms-python.python-2026.14.0-win32-x64.vsix](ms-python.python-2026.14.0-win32-x64.vsix) | Python | `ms-python.python` | 2026.14.0 | win32-x64 | 9.4 MB | 已装 |
| [ms-python.vscode-pylance-2026.4.1.vsix](ms-python.vscode-pylance-2026.4.1.vsix) | Pylance | `ms-python.vscode-pylance` | 2026.4.1 | 通用 | 28.0 MB | 已装 |
| [ms-python.vscode-python-envs-1.46.0-win32-x64.vsix](ms-python.vscode-python-envs-1.46.0-win32-x64.vsix) | Python Environments | `ms-python.vscode-python-envs` | 1.46.0 | win32-x64 | 1.7 MB | 已装 |
| [ms-vscode.cmake-tools-1.25.10.vsix](ms-vscode.cmake-tools-1.25.10.vsix) | CMake Tools | `ms-vscode.cmake-tools` | 1.25.10 | 通用 | 6.6 MB | 已装 |
| [ms-vscode.cpp-devtools-0.9.3.vsix](ms-vscode.cpp-devtools-0.9.3.vsix) | C/C++ DevTools | `ms-vscode.cpp-devtools` | 0.9.3 | 通用 | 0.2 MB | 已装 |
| [ms-vscode.cpptools-1.35.6-win32-x64.vsix](ms-vscode.cpptools-1.35.6-win32-x64.vsix) | C/C++ | `ms-vscode.cpptools` | 1.35.6 | win32-x64 | 101.9 MB | 已装 |
| [ms-vscode-remote.remote-wsl-1.104.7.vsix](ms-vscode-remote.remote-wsl-1.104.7.vsix) | Remote - WSL | `ms-vscode-remote.remote-wsl` | 1.104.7 | 通用 | 1.6 MB | 已装 |
| [oderwat.indent-rainbow-8.4.0.vsix](oderwat.indent-rainbow-8.4.0.vsix) | indent-rainbow | `oderwat.indent-rainbow` | 8.4.0 | 通用 | 0.0 MB | 已装 |
| [rajsrikar.colorize-folder-tree-0.0.8.vsix](rajsrikar.colorize-folder-tree-0.0.8.vsix) | Colorize Folder Tree | `RajSrikar.colorize-folder-tree` | 0.0.8 | 通用 | 2.2 MB | 已装 |
| [tomoki1207.pdf-1.2.2.vsix](tomoki1207.pdf-1.2.2.vsix) | vscode-pdf | `tomoki1207.pdf` | 1.2.2 | 通用 | 3.1 MB | 已装 |
| [usernamehw.errorlens-3.30.0.vsix](usernamehw.errorlens-3.30.0.vsix) | Error Lens | `usernamehw.errorlens` | 3.30.0 | 通用 | 0.1 MB | 已装 |
| [vscode-icons-team.vscode-icons-13.0.0.vsix](vscode-icons-team.vscode-icons-13.0.0.vsix) | vscode-icons | `vscode-icons-team.vscode-icons` | 13.0.0 | 通用 | 2.4 MB | 已装 |
| [zhuangtongfa.material-theme-3.20.7.vsix](zhuangtongfa.material-theme-3.20.7.vsix) | One Dark Pro | `zhuangtongfa.material-theme` | 3.20.7 | 通用 | 0.3 MB | 已装 |

- 全部 22 个都是第 10 节当前工作区已装的扩展（Error Lens、Todo Tree、indent-rainbow、Git Graph 也已装入本工作区）。
- 4 个平台专用包（`win32-x64`）：`ms-python.debugpy`、`ms-python.python`、`ms-python.vscode-python-envs`、`ms-vscode.cpptools`；其余 18 个为通用包。
