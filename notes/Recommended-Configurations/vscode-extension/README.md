# VS Code 扩展推荐

[← 返回笔记索引](../../README.md)

按用途分组给一套"够用就好"的扩展清单。装多了只会变慢，先按下面「必装」那一组来，缺什么再补。

## 1. 怎么装

**图形界面：** `Ctrl + Shift + X` 打开扩展面板，搜名字点安装。

**命令行（推荐，可一键复制到新机器）：**

```powershell
code --install-extension ms-vscode.cpptools
```

前提是 `code` 在 PATH 里——安装 VS Code 时勾选 "Add to PATH"，或者手动把 `...\Microsoft VS Code\bin` 加进 PATH。导出当前已装列表：

```powershell
code --list-extensions > my-extensions.txt
```

## 2. 通用必装

| 扩展 | 扩展 ID | 作用 |
|---|---|---|
| EditorConfig for VS Code | `editorconfig.editorconfig` | 统一缩进、换行风格（配合 `.editorconfig`） |
| Error Lens | `usernamehw.errorlens` | 错误直接显示在出错行尾，不用悬停 |
| Todo Tree | `gruntfuggly.todo-tree` | 汇总所有 `TODO` / `FIXME`，一眼看全 |
| Path Intellisense | `christian-kohler.path-intellisense` | 输入路径时自动补全文件名 |
| Better Comments | `aaron-bond.better-comments` | 注释按 `TODO` `!` `?` 上色，扫代码更快 |
| indent-rainbow | `oderwat.indent-rainbow` | 缩进层级上色，嵌套深的代码不迷路 |
| Git Graph | `mhutchie.git-graph` | 图形化提交历史，分支合并关系一目了然 |

> Error Lens 装上会明显提高可读性；Git Graph 看分支合并关系够用，这里不再推荐带付费功能的 GitLens。

### 2.1 EditorConfig 是干什么的

EditorConfig 是一套**编辑器中立**的风格约定：项目根目录放一个 `.editorconfig`，所有编辑器打开项目文件时照着它设置缩进、换行符、编码。解决的是"A 用 Tab、B 用 4 空格、C 提交了 CRLF"这种无意义的 diff。

它**只管编辑器行为**（缩进、换行、编码、行尾空格、末尾空行、行宽），不排版代码、不检查语法，也替代不了 clang-format / Prettier——开了 `editor.formatOnSave` 时真正排版的是格式化器，EditorConfig 只负责"用哪种风格"。

规则按区间匹配，从文件所在目录往上找，越近越优先；`root = true` 表示不再往上找。仓库根目录可以放这样一份：

```ini
root = true

[*]
charset = utf-8
end_of_line = lf
indent_style = space
indent_size = 4
insert_final_newline = true
trim_trailing_whitespace = true

# Markdown 的硬换行靠行尾空格，不能删
[*.md]
trim_trailing_whitespace = false

# Makefile 必须 Tab —— 这条能防住最容易踩的坑
[Makefile]
indent_style = tab

# JSON / YAML 通常 2 空格
[*.{json,yml,yaml}]
indent_size = 2
```

VS Code 里装了上表的 `editorconfig.editorconfig` 扩展后自动生效，无需配置；支持 `indent_style`、`indent_size`、`tab_width`、`end_of_line`、`charset`、`trim_trailing_whitespace`、`insert_final_newline`、`max_line_length`。

三点注意：

- VS Code **本身不解析** `.editorconfig`，不装扩展就完全不生效（Visual Studio 完整版 IDE、JetBrains 系原生支持）；
- `trim_trailing_whitespace`、`insert_final_newline` 是**保存时**由扩展处理的；
- 就算有 `[Makefile] indent_style = tab`，从别处粘贴进 Makefile 的内容仍可能被改写，改完还是要确认缩进是 Tab（配合 `renderWhitespace: boundary` 一眼就能看出来）。

## 3. C / C++ 与构建

| 扩展 | 扩展 ID | 作用 | 备注 |
|---|---|---|---|
| C/C++ | `ms-vscode.cpptools` | IntelliSense、跳转、调试 | **必装**，微软官方 |
| C/C++ Extension Pack | `ms-vscode.cpptools-extension-pack` | 打包 C/C++ + CMake Tools | 图省事装这个 |
| CMake Tools | `ms-vscode.cmake-tools` | 识别 `CMakeLists.txt`，一键 configure/build/debug | 用 CMake 的项目必备 |
| Makefile Tools | `ms-vscode.makefile-tools` | 解析 Makefile，提供编译配置 | 写 make 的工程用 |
| clangd | `llvm-vs-code-extensions.vscode-clangd` | 更快的 C++ 语言服务 | **和 C/C++ 的 IntelliSense 二选一**，别同时开 |
| CodeLLDB | `vadimcn.vscode-lldb` | 用 LLDB 调试（配合 clangd） | 需要调试时再装 |

配 MinGW 的话，`C_Cpp.default.compilerPath` 指向本机的 `g++.exe` 即可（见第 7 节配置）。

## 4. 嵌入式 / 单片机

| 扩展 | 扩展 ID | 作用 |
|---|---|---|
| Cortex-Debug | `marus25.cortex-debug` | 调试 Cortex-M，配合 OpenOCD / J-Link / ST-Link，看寄存器和外设 |
| STM32 VS Code Extension | `stmicroelectronics.stm32-vscode-extension` | ST 官方，从 CubeMX 工程导入、配置交叉编译 |
| PlatformIO IDE | `platformio.platformio-ide` | 一站式嵌入式开发（自带工具链、库管理、串口监视） |
| Hex Editor | `ms-vscode.hexeditor` | 看 `.bin` / `.hex` 原始数据，核对烧录内容 |

用 Arm GNU Toolchain 交叉编译的话，配合 Cortex-Debug 是最常见的组合；烧录一般交给 OpenOCD 或 STM32CubeProgrammer。

## 5. Python / 仿真

| 扩展 | 扩展 ID | 作用 |
|---|---|---|
| Python | `ms-python.python` | 语法、调试、虚拟环境管理（装它会自动带上 Pylance） |
| Pylance | `ms-python.vscode-pylance` | 类型检查与补全，Python 体验的一半靠它 |
| Jupyter | `ms-toolsai.jupyter` | 直接在 VS Code 里跑 `.ipynb`，做仿真数据分析很方便 |

项目统一使用仓库根目录的 `.venv`：装 MuJoCo 等包都用它，VS Code 右下角选解释器指向 `.venv\Scripts\python.exe`，别用全局的。

## 6. 配置 / 文档 / 其他

| 扩展 | 扩展 ID | 作用 |
|---|---|---|
| YAML | `redhat.vscode-yaml` | YAML 校验和补全（schema 支持） |
| Even Better TOML | `tamasfe.even-better-toml` | TOML 高亮校验 |
| Rainbow CSV | `mechatroner.rainbow-csv` | CSV 按列上色，看日志/数据表舒服 |
| Markdown All in One | `yzhang.markdown-all-in-one` | 目录、快捷键、表格格式化 |
| markdownlint | `davidanson.vscode-markdownlint` | Markdown 风格检查 |
| Remote - SSH | `ms-vscode-remote.remote-ssh` | 直接编辑远程开发板 / 服务器的代码 |
| Remote - WSL | `ms-vscode-remote.remote-wsl` | 在 WSL 里开发，Linux 工具链直接用 |
| vscode-icons | `vscode-icons-team.vscode-icons` | 文件和文件夹图标主题（装完 `File > Preferences > Theme > File Icon Theme > VSCode Icons` 启用） |
| Colorize Folder Tree | `RajSrikar.colorize-folder-tree` | 资源管理器里按嵌套层级给文件夹树加 6 色循环的缩进边框，层级深浅一眼可见；限制见第 9 节 |

## 7. 推荐设置（settings.json）

`Ctrl + Shift + P` → `Preferences: Open User Settings (JSON)`，按需抄：

```json
{
  "editor.formatOnSave": true,
  "files.autoSave": "onFocusChange",
  "files.encoding": "utf8",
  "editor.tabSize": 4,
  "editor.renderWhitespace": "boundary",
  "editor.rulers": [100],

  "terminal.integrated.defaultProfile.windows": "PowerShell",

  "C_Cpp.default.compilerPath": "D:/App/mingw64/bin/g++.exe",
  "C_Cpp.default.cppStandard": "c++17",
  "C_Cpp.default.cStandard": "c17",
  "C_Cpp.default.intelliSenseMode": "windows-gcc-x64",

  "cmake.generator": "MinGW Makefiles",
  "cmake.configureOnOpen": true,

  "files.associations": {
    "*.h": "c"
  }
}
```

几点说明：

- `files.encoding` 设 `utf8`，避免中文注释乱码；
- `renderWhitespace: boundary` 能看出 Tab 和空格的区别（写 Makefile 时救命）；
- `C_Cpp.default.compilerPath` 换成你本机 g++ 的实际路径；
- 只想对某个项目生效，就把这些写进项目里的 `.vscode/settings.json`。

## 8. 项目级推荐（团队/多机）

在项目里建 `.vscode/extensions.json`，别人打开项目会收到"是否安装推荐扩展"的提示：

```json
{
  "recommendations": [
    "ms-vscode.cpptools",
    "ms-vscode.cmake-tools",
    "redhat.vscode-yaml",
    "editorconfig.editorconfig"
  ]
}
```

## 9. 注意事项

| 问题 | 说明 |
|---|---|
| 装太多变卡 | 扩展跑在独立进程，但大工程里 IntelliSense 仍然吃内存；不用的禁掉 |
| clangd 和 C/C++ 打架 | 两个都提供 C++ 语言服务，选一个；同时开会出现重复补全、跳转错乱 |
| 扩展更新后行为变化 | 关键工程可以锁扩展版本（扩展页右键 → "Install Another Version"） |
| 公司网络装不上 | 扩展市场走 HTTPS；可配置代理 `http.proxy`，或离线 VSIX 安装 |
| 中文乱码 | 设置 `files.encoding: utf8`，并确认文件本身是 UTF-8 |
| Colorize Folder Tree 改 VS Code 安装目录 | 它要改写 VS Code 安装目录里的 workbench HTML 来注入 CSS：开启 / 关闭或更新后自动恢复时需要写权限（系统安装版要管理员），VS Code 可能提示安装损坏（"installation appears to be corrupt"），属预期；只支持 VS Code 1.113.0 及以上；不想动安装目录就别装，改用 User Installer 可免管理员 |

## 10. 当前工作区实际在用的扩展

`my_collection` 工作区绑定的是 VS Code 默认配置文件（`__default__profile__`），用 `code --list-extensions --show-versions` 导出的当前已装扩展（2026-12-19 核对，共 22 个）：

| 扩展 | 扩展 ID | 版本 | 说明 |
|---|---|---|---|
| Python | `ms-python.python` | 2026.14.0 | 语法、调试、虚拟环境入口 |
| Python Debugger | `ms-python.debugpy` | 2026.6.0 | 随 Python 扩展自动装的调试后端 |
| Pylance | `ms-python.vscode-pylance` | 2026.4.1 | 类型检查与补全 |
| Python Environments | `ms-python.vscode-python-envs` | 1.46.0 | 统一管理 Python 环境（自动安装） |
| C/C++ | `ms-vscode.cpptools` | 1.35.6 | IntelliSense、跳转、调试 |
| C/C++ DevTools | `ms-vscode.cpp-devtools` | 0.9.3 | C/C++ 增强开发工具（微软，配合 cpptools） |
| CMake Tools | `ms-vscode.cmake-tools` | 1.25.10 | 识别 `CMakeLists.txt`，一键 configure/build/debug |
| Remote - WSL | `ms-vscode-remote.remote-wsl` | 1.104.7 | 在 WSL 里开发 |
| EditorConfig | `editorconfig.editorconfig` | 0.18.2 | 按 `.editorconfig` 统一缩进/换行 |
| Better Comments | `aaron-bond.better-comments` | 3.2.0 | 注释按 `TODO`/`!`/`?` 上色 |
| Bookmarks | `alefragnani.bookmarks` | 14.2.0 | 给行打书签，快速跳转 |
| Excel to Markdown table | `csholmq.excel-to-markdown-table` | 1.4.0 | 复制 Excel 内容转成 Markdown 表格，整理笔记用 |
| Draw.io Integration | `hediet.vscode-drawio` | 1.24.0 | 在 VS Code 里画/改 `.drawio` 流程图 |
| vscode-pdf | `tomoki1207.pdf` | 1.2.2 | 直接在编辑器里预览 PDF |
| MATLAB | `mathworks.language-matlab` | 1.3.17 | MATLAB 语法高亮、代码分析与调试（配合本机 MATLAB） |
| One Dark Pro | `zhuangtongfa.material-theme` | 3.20.7 | 配色主题（当前用 `One Dark Pro Darker`） |
| vscode-icons | `vscode-icons-team.vscode-icons` | 13.0.0 | 文件和文件夹图标主题 |
| Colorize Folder Tree | `RajSrikar.colorize-folder-tree` | 0.0.8 | 资源管理器文件夹层级彩色缩进边框（6 色循环） |
| Error Lens | `usernamehw.errorlens` | 3.30.0 | 错误直接显示在出错行尾，不用悬停 |
| indent-rainbow | `oderwat.indent-rainbow` | 8.4.0 | 缩进层级上色，嵌套深的代码不迷路 |
| Todo Tree | `Gruntfuggly.todo-tree` | 0.0.226 | 汇总所有 `TODO` / `FIXME`，一眼看全 |
| Git Graph | `mhutchie.git-graph` | 1.30.0 | 图形化提交历史，分支合并关系一目了然 |

- 其中 Python Debugger、Pylance、Python Environments 是装 `ms-python.python` 时带的依赖，不必单独装。
- 其余未列入第 2~6 节的扩展（Bookmarks、Excel to Markdown table、Draw.io、vscode-pdf、MATLAB、One Dark Pro、C/C++ DevTools）在本工作区确实在用，按需保留即可。
- 备选里带付费功能的是 GitLens，已从推荐表移除；改用免费的 Git Graph（需看某行历史时可直接用 `git blame` / `git log -L`）。

## 11. 离线安装包

第 10 节这些扩展的 `.vsix` 离线安装包（与当前已装版本一致，共 22 个、约 235.4 MB）已上传到 Netlify。

**在线下载：** [扩展补给站 — 22 个 VS Code 离线扩展包](https://6b2b7eef4a76f03d01126ff4--gleaming-smakager-0410cc.netlify.app/)（点扩展名或「下载」按钮直接保存 `.vsix`）。

下载后离线安装：`code --install-extension xxx.vsix`（4 个 `win32-x64` 平台包只能用在 Windows x64，其余为通用包）。
