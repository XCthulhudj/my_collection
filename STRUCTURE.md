# 仓库结构说明

这份文件只描述"东西放在哪、怎么用"，不记录具体知识点。知识点看各自目录的笔记。

## 1. 这个仓库是什么

个人知识库，内容分以下几类：

| 内容 | 位置 | 说明 |
|---|---|---|
| 网站收藏 | `websites.md` | 单个文件，按用途分 6 类，顶部有索引 |
| 笔记与教程 | `notes/` | 按主题分目录，每目录一份 `README.md` 做入口 |
| 代码示例 | `code/` | 可运行的最小工程：构建工具、Python、VS Code 配置、仿真 |
| 软件安装记录 | `app/` | 索引在 `README.md`（速查表），细则在 `toolchains.md` / `pip-package.md` / `software.md` |
| 工作目录 | `build/` | 本机脚本与临时产物，**不进仓库** |
| 上下文记录 | `log/` | 按 CONTEXT.md 模板记录的进度日志（由 AGENTS.md 的「上下文记录目录」启用） |

## 2. 顶层布局

```text
my_collection/
├── README.md              # 总入口：仓库结构、网站分类、笔记索引、维护约定
├── websites.md            # 网站收藏（6 类 + 参考文章）
├── STRUCTURE.md           # 本文件：结构说明
├── AGENTS.md              # 工作区 AI 约束（顶层规则）
├── CONTEXT.md             # 上下文与进度记录模板（从属于 AGENTS.md，是否启用看 AGENTS.md 里的目录设置）
├── log/                   # 上下文与进度记录（入口 INDEX.md，AGENTS.md 的「上下文记录目录」）
├── app/
│   ├── README.md          # 软件安装记录索引（速查表 + 文件索引）
│   ├── toolchains.md      # 工具链与环境：Python、Git、CMake、Arm GNU、RT-Thread Env
│   ├── pip-package.md     # pip 安装的 Python 包：MuJoCo
│   └── software.md        # 应用软件：KiCad 等
├── code/                  # 代码示例：cmake_demo / html_demo / makefile_demo / scons_demo / python_demo / vscode_c_demo / simulation（总索引 code/README.md）
├── notes/                 # 笔记与教程（详见第 3 节）
├── rt-thread/             # Git 子模块：RT-Thread v5.1.x 源码
├── .gitmodules            # 子模块定义（rt-thread → github.com/RT-Thread/rt-thread）
├── .gitignore             # 忽略 build/、.venv/、__pycache__、日志等
├── build/                 # 工作目录：脚本 + 临时产物（本地，不推送）
├── .vscode/               # VS Code 工作区设置（cmake.sourceDirectory → code/cmake_demo）
└── .venv/                 # 本机 Python 虚拟环境（忽略，Python 3.13）
```

## 3. notes 布局

```text
notes/
├── README.md                        # 笔记总索引（目录树 + 主题表）
├── Programming-Language/            # 编程语言与工具
│   ├── CLI/                         # 命令行 / 构建工具
│   │   ├── bash.md                  # Shell 常用命令
│   │   ├── CMD_PowerShell_Ubuntu_命令对照表.md  (+.pdf)
│   │   ├── cmake/                   # CMake 笔记 + example-basic / example-lib
│   │   ├── git/                     # Git 常用命令（PDF）+ 进阶笔记
│   │   ├── makefile/                # 基础 + Windows mingw32-make + example-windows
│   │   ├── pip/                     # PyPI 镜像源（临时 -i / 永久配置）
│   │   ├── powershell/              # PowerShell 基础 + clean.ps1 示例
│   │   ├── scons/                   # SCons 写法 + example
│   │   ├── tcl/                     # Tcl 基础 + Vivado 命令
│   │   └── vim/                     # Vim 模式、常用按键、Git 默认编辑器
│   ├── C_Cplusplus/                 # C 语言笔记（语法 / 官方库，进行中）
│   ├── html/                        # HTML 常用标签与用途
│   ├── mujoco-xml/                  # MJCF 模型标签与属性
│   ├── python/                      # Python 常用库 + MuJoCo API + 随记（含 picture/）
│   └── yaml/                        # YAML 语法与常见坑
├── arm-startup/                     # 读懂 STM32 启动文件（汇编）
├── linux/ubuntu/                    # Ubuntu 桌面快捷键（shortcuts.md）+ 终端命令（terminal-commands.md）
├── nextpilot/                       # NextPilot bsps 与 QEMU 仿真
├── Theory-Study/                    # 理论笔记（入口 README.md）
│   ├── Basic-Defination/            # 力、电等基础定义（Electricity 待补）
│   ├── Control-Theory/              # 经典 / 现代 / 机械臂 / 轨迹规划，sim/ 放 MATLAB 程序
│   └── Mathematics/                 # Practical-Mathematics / Signal-Analysis（待建）
├── vscode/                          # VS Code 扩展推荐与设置
└── windows/                         # Windows 使用技巧
```

## 4. 各类内容怎么用

**网站收藏**：`websites.md` 一个文件到底，分类加锚点。加新站不需要建文件，在对应分类表里加一行。

**软件安装**：`app/README.md` 只做索引（速查表：软件 / 推荐版本 / 干什么用 / 安装方式 + 文件索引）；细则按类型分文件——`toolchains.md`（Python、Git、CMake、Arm GNU Toolchain、RT-Thread Env）、`pip-package.md`（pip 装的 Python 包，如 MuJoCo）、`software.md`（应用软件，如 KiCad）。每款软件固定四段：干什么用 / 选哪个版本 / 怎么装 / 怎么验证。

**笔记**：语言、命令行、构建工具放 `notes/Programming-Language/`；系统、硬件、工程类放 `notes/` 顶层。每个主题目录里 `README.md` 是入口，正文、生成的 PDF / 图片、示例工程都放同一目录。

**示例工程**：笔记自带的可运行示例用 `example-*/` 命名（如 `cmake/example-basic`、`scons/example`、`makefile/example-windows`）；独立的可运行示例放在 `code/` 下（`cmake_demo`、`html_demo`、`makefile_demo`、`scons_demo`、`python_demo`、`vscode_c_demo`、`simulation/`），入口见 [code/README.md](code/README.md)，各配 `.gitignore` 忽略 `build/`、`bin/` 等产物。

## 5. 命名与链接约定

- 目录名用英文小写短名（`bash`、`cmake`、`nextpilot`），避免中文路径在命令里转义麻烦。
- 生成的 PDF / PNG 与源文件（`.html` / `.md`）放一起，方便重新生成。
- 笔记之间的相对链接按层级写；目录被移动后，返回索引的 `../README.md` 要跟着改层数。
- 校验命令（在仓库根目录）：

```powershell
powershell -ExecutionPolicy Bypass -File build\scripts\check-links.ps1
```

脚本会自动跳过 `.gitmodules` 里登记的子模块（如 `rt-thread/`）、`build/`、`.venv/`，只校验自己写的 Markdown。

## 6. 工作目录 build/

不进版本库，放本机脚本和临时产物：

| 文件 | 用途 |
|---|---|
| `scripts/html-to-pdf.ps1` | Chrome 无头模式把 HTML 打印成 PDF（中文正常） |
| `scripts/pdf-preview.py` | PDF 渲染成 PNG，用于检查排版或导出单页图片 |
| `scripts/check-links.ps1` | 校验所有 Markdown 里的本地相对链接 |
| `scripts/md2html.py` | Markdown 转单文件 HTML 并生成 `index.html` 入口 |
| `config/` | 脚本配套的配置样例 |

Python 统一用虚拟环境 `.venv`

## 7. 维护约定

- **加网站**：`websites.md` 对应分类表加一行。
- **加软件**：细则写进对应分类文件（`toolchains.md` / `pip-package.md` / `software.md`，新类型就新建一个同目录 `.md`），四段齐全，并在 `app/README.md` 的速查表与文件索引各加一行。
- **加笔记**：`notes/` 下建主题目录 + `README.md` 入口，再更新 `notes/README.md` 和根 `README.md` 的索引表。
- **加代码示例**：放 `code/<主题>_demo/`，自带源码 + 简短 README，并在 [code/README.md](code/README.md) 登记一行；构建产物不进库（`build/`、`bin/` 已被 `.gitignore` 忽略）。
- **不动手写笔记的内容**：`python/`、`C_Cplusplus/`、`mujoco-xml/`、`html/`、`bash.md`、`CMD_PowerShell_Ubuntu_命令对照表.md`、`makefile学习笔记.md` 属于个人手写内容，整理时只在索引里描述，不改正文；需要改先确认。
- 提交前跑一次 `check-links.ps1`。

## 8. 当前已知待办

| 项 | 状态 |
|---|---|
| `notes/Theory-Study/` | 有 README 入口；轨迹规划有笔记 + `sim/` 下 MATLAB 程序（自带 `selftest_trajectory` 自检）；Physics 有内容；Electricity / classic / modern / robotic-arm 仍是 0 字节占位，Mathematics 目录待建 |
| `notes/Programming-Language/C_Cplusplus/` | 进行中（C 语法 / 官方库） |
| `code/simulation/mujoco/src/start_simulation.bat` | 启动脚本路径有误（激活的 `.venv` 位置不对、`examples.test_demo` 源码缺失），已在 `code/simulation/README.md` 记录，待确认后修 |
| `rt-thread/` | 子模块（v5.1.x），初始化后约 4.6 万个文件，不计入链接校验 |
