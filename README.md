# 个人收藏与笔记

存放日常收藏的**网站**、**笔记教程**、**代码示例**和**软件安装记录**：网站集中在一个 `websites.md`，笔记按主题放 `notes/`，代码示例放 `code/`，软件安装放 `app/`，辅助脚本和临时产物放本地工作目录 `build/`（不进仓库）。

## 仓库结构

| 路径 | 说明 |
|---|---|
| [websites.md](websites.md) | 网站收藏，按 9 类分节，顶部有快速索引 |
| [notes/](notes/README.md) | 笔记与教程：按大类（软件使用 / 编程语言与工具 / 推荐配置 / 快捷键 / 理论笔记）分目录，每个目录有 `README.md` 入口 |
| [code/](code/README.md) | 代码示例：`cmake_demo`、`html_demo`、`makefile_demo`、`scons_demo`、`python_demo`、`vscode_c_demo`、`simulation`（matlab / mujoco） |
| [app/](app/README.md) | 软件安装记录（索引）：工具链 [toolchains/](app/toolchains/README.md)、pip 包 [pip-package/](app/pip-package/README.md)、工具箱 [toolkits/](app/toolkits/README.md)、Windows / Linux / Android 应用软件 |
| `build/` | 本地工作目录（脚本、临时产物），已在 `.gitignore` 中排除 |
| `rt-thread/` | Git 子模块：RT-Thread v5.1.x 源码 |
| [STRUCTURE.md](STRUCTURE.md) | 结构说明：各类内容怎么用、命名与维护约定 |
| [AGENTS.md](AGENTS.md) | 工作区 AI 约束：修改范围、流程、交付格式 |
| [CONTEXT.md](CONTEXT.md) | 上下文与进度记录模板；是否启用由 AGENTS.md 的「上下文记录目录」决定 |
| [log/](log/INDEX.md) | 上下文与进度记录索引（AGENTS.md 的「上下文记录目录」） |

## 网站收藏

全部收录在 [websites.md](websites.md)，按以下 9 类组织：

| 分类 | 收录内容 |
|---|---|
| 硬件与 PCB | 开源硬件项目、原理图 / PCB、电源与器件、KiCad / EDA |
| 机械与三维 | CAD 模型库、零件与装配体 |
| 嵌入式与构建工具 | RT-Thread / QEMU、Makefile、SCons |
| 控制与机器人 | 倒立摆、轨迹规划、路径规划 |
| Linux 与 WSL | Ubuntu 入门 / 安装 / 换源、WSL2、pyenv |
| 软件与工具资源 | 软件资源站、部署平台、第三方服务 |
| 代码托管与协作 | GitHub、Gitee |
| AI 助手 | 对话式 AI、代码辅助 |
| 技术学习与社区 | 技术博客、教程、问答 |

## 笔记与教程

按大类放在 `notes/` 下：软件使用、编程语言与工具、推荐配置、快捷键、理论笔记，完整结构见 [notes/README.md](notes/README.md)。

### 软件使用（`notes/How2Use-Software/`）

| 主题 | 内容 | 入口 |
|---|---|---|
| NextPilot | bsps 目录说明（ndt / px4 / sitl + qemu）、QEMU 仿真链路与运行、Kconfig 工具链 | [nextpilot/](notes/How2Use-Software/nextpilot/README.md) |

### 编程语言（`notes/Programming-Language/`）

| 主题 | 内容 | 入口 |
|---|---|---|
| ARM 启动汇编 | 读懂 STM32 启动文件：向量表、Reset_Handler、.data/.bss 搬运 | [arm-startup/](notes/Programming-Language/arm-startup/README.md) |
| C / C++ | C 语言语法与官方库（进行中） | [C_Cplusplus/](notes/Programming-Language/C_Cplusplus/README.md) |
| HTML | 常用标签与用途 | [html/](notes/Programming-Language/html/README.md) |
| MuJoCo XML | MJCF 标签与属性写法 | [mujoco-xml/](notes/Programming-Language/mujoco-xml/README.md) |
| Python | 常用库索引、MuJoCo API、日常随记 | [python/](notes/Programming-Language/python/README.md) |
| pip 镜像源 | 常用 PyPI 镜像源、临时 `-i` 与永久配置 | [pip/](notes/Programming-Language/python/pip/README.md) |
| pyenv（Linux） | Python 多版本解释器管理：pyenv 安装、版本切换与常用命令 | [pyenv-linux/](notes/Programming-Language/python/pyenv-linux/README.md) |
| YAML | 语法符号、缩进、多行字符串、常见坑 | [yaml/](notes/Programming-Language/yaml/README.md) |

### 命令行与构建工具（`notes/Programming-Language/CLI/`）

| 主题 | 内容 | 入口 |
|---|---|---|
| Bash | Shell 常用命令速查 | [bash/](notes/Programming-Language/CLI/bash/README.md) |
| Ubuntu 终端命令 | apt / dpkg 软件包管理（表格） | [bash/terminal-commands.md](notes/Programming-Language/CLI/bash/terminal-commands.md) |
| CMD | 批处理小片段：`set /p` 输入、`choice` 选项、`timeout` 等待 | [cmd/README.md](notes/Programming-Language/CLI/cmd/README.md) |
| CMD / PowerShell / Ubuntu 对照 | 三个平台常用命令对照 | [对照表](notes/Programming-Language/CLI/CMD_PowerShell_Ubuntu_命令对照表.md) |
| Git | 常用命令速查（PDF）与进阶笔记 | [git/](notes/Programming-Language/CLI/git/README.md) |
| Makefile | 基础语法 + Windows mingw32-make 实战 / Linux 示例（含可运行示例） | [makefile/](notes/Programming-Language/CLI/makefile/README.md) |
| CMake | 最小工程、两种常用结构、常用函数与坑（含可运行示例） | [cmake/](notes/Programming-Language/CLI/cmake/README.md) |
| SCons | SConstruct/SConscript 写法、常用 API、可运行示例 | [scons/](notes/Programming-Language/CLI/scons/README.md) |
| PowerShell | 输出/判断/循环/函数/删除/路径判断，含 examples/ 脚本示例 | [powershell/](notes/Programming-Language/CLI/powershell/README.md) |
| Tcl | 基本语法、列表与过程、Vivado 常用命令、常见坑 | [tcl/](notes/Programming-Language/CLI/tcl/README.md) |
| Vim | 三种模式、常用按键、Git 默认编辑器、最小 vimrc | [vim/](notes/Programming-Language/CLI/vim/README.md) |
| nano | 空文件（待补） | [nano/](notes/Programming-Language/CLI/nano/README.md) |

### 推荐配置（`notes/Recommended-Configurations/`）

| 主题 | 内容 | 入口 |
|---|---|---|
| VS Code 扩展推荐 | 扩展推荐（含当前工作区已装清单与[离线安装包](https://6b2b7eef4a76f03d01126ff4--gleaming-smakager-0410cc.netlify.app/)）、推荐设置、项目级推荐配置 | [vscode-extension/](notes/Recommended-Configurations/vscode-extension/README.md) |
| 工作区三件套 | 给 AI 的通用项目约束模板 `AGENTS.md` / `CONTEXT.md` / `STAGE.md`（[在线版](https://6b263a22a7b5f66f8f2c2d6c--quiet-granita-a1e5b9.netlify.app/) + ZIP 下载） | [agents-constraint-template/](notes/Recommended-Configurations/agents-constraint-template/README.md) |

### 快捷键（`notes/Shortcut-Key/`）

| 主题 | 内容 | 入口 |
|---|---|---|
| Ubuntu 桌面快捷键 | 窗口 / 工作区 / 终端 / 文件管理器 / 截图（含 PNG + PDF） | [linux/ubuntu/](notes/Shortcut-Key/linux/ubuntu/README.md) |
| Windows 技巧 | 地址栏直接开 cmd / powershell、Win + R 技巧 | [windows/](notes/Shortcut-Key/windows/README.md) |
| 嘉立创 EDA 专业版 | 空文件（待补） | [lceda-pro/](notes/Shortcut-Key/lceda-pro/README.md) |
| VS Code 快捷键 | 空文件（待补） | [vscode/](notes/Shortcut-Key/vscode/README.md) |

### 理论笔记（`notes/Theory-Study/`）

| 主题 | 内容 | 入口 |
|---|---|---|
| 理论笔记 | 控制理论（轨迹规划 + MATLAB 仿真）、基础定义（Physics；Electricity 待补）、英语符号读法（English-words.md）、数学目录待建 | [Theory-Study/](notes/Theory-Study/README.md) |

## 使用建议

- **电子硬件设计：** 优先查阅 OSHWHub 上的开源工程，参考原理图、PCB 布局和程序实现。
- **机械结构设计：** 在 GrabCAD 中搜索相近零件或装配体，作为三维建模和结构设计参考。
- **代码学习与管理：** 使用 GitHub 或 Gitee 搜索开源项目，并通过 Git 管理自己的代码版本。
- **技术问题排查：** 可结合 CSDN、开源项目文档和 AI 助手交叉验证解决方案。
- **软件安装：** 软件资源网站可用于了解工具，但安装包应尽量从软件官网或可信发布渠道获取，并留意授权要求。

## 维护约定

- **加网站：** 直接在 [websites.md](websites.md) 对应分类的表格里加一行，不需要新建文件。
- **加笔记：** 按大类放 `notes/` 下的 `How2Use-Software/`（软件使用）、`Programming-Language/`（语言与工具）、`Recommended-Configurations/`（推荐配置）、`Shortcut-Key/`（快捷键）、`Theory-Study/`（理论）；按主题建目录（英文小写短名，如 `bash`、`ubuntu`），目录内放 `README.md` 做索引，再更新本页表格，写法见 [notes/README.md](notes/README.md)。
- **加软件安装：** 工具链放 [app/toolchains/](app/toolchains/README.md)、pip 包放 [app/pip-package/](app/pip-package/README.md)、工具箱放 [app/toolkits/](app/toolkits/README.md)、桌面软件按平台放 `app/software-for-windows/`、`app/software-for-linux/`、`app/software-for-android/`；按「用途 / 版本选择 / 安装步骤 / 验证」四段补一节，并在 [app/README.md](app/README.md) 的分类索引和速查表各加一行。
- 生成的中间文件（PDF 预览图、日志等）不要提交；辅助脚本和临时产物统一放 `build/`，该目录已被 `.gitignore` 排除。
- 改完 Markdown 后可跑一次 `powershell -ExecutionPolicy Bypass -File build\scripts\check-links.ps1` 校验本地链接。
