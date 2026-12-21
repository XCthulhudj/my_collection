# 笔记与教程

按主题分目录存放。语言与命令行工具统一放在 `notes/Programming-Language/` 下，系统 / 硬件 / 工程相关的放在 `notes/` 顶层。

## 目录结构

```text
notes/
├── Programming-Language/          # 编程语言与命令行工具
│   ├── CLI/                       # 各类命令行 / 构建工具
│   │   ├── bash.md
│   │   ├── CMD_PowerShell_Ubuntu_命令对照表.md
│   │   ├── cmake/
│   │   ├── git/
│   │   ├── makefile/
│   │   ├── pip/
│   │   ├── powershell/
│   │   ├── scons/
│   │   ├── tcl/
│   │   └── vim/
│   ├── mujoco-xml/                # MJCF 模型描述
│   ├── python/                    # Python 常用库与随记
│   ├── C_Cplusplus/               # C / C++（进行中）
│   ├── html/                      # HTML 常用标签
│   └── yaml/
├── arm-startup/                   # 读懂 STM32 启动文件
├── linux/ubuntu/                  # Ubuntu 桌面快捷键 + 终端命令（apt/dpkg）
├── nextpilot/                     # NextPilot bsps 与 QEMU 仿真
├── Theory-Study/                  # 理论笔记
│   ├── Basic-Defination/          # 力、电等基础定义（Electricity 待补）
│   ├── Control-Theory/            # 经典 / 现代 / 机械臂 / 轨迹规划（含 sim/ MATLAB 程序）
│   └── Mathematics/               # Practical-Mathematics / Signal-Analysis（待建）
├── vscode/                        # 扩展推荐与设置
└── windows/                       # Windows 使用技巧
```

## 主题索引

| 主题 | 目录 | 内容 |
|---|---|---|
| ARM 启动汇编 | [arm-startup/](arm-startup/README.md) | 指示 vs 指令、寄存器、向量表、`.data/.bss` 搬运、常见坑 |
| Linux / Ubuntu | [linux/ubuntu/](linux/ubuntu/README.md) | 桌面快捷键（[shortcuts.md](linux/ubuntu/shortcuts.md)，含图片 + PDF + HTML 源文件）、终端命令（[terminal-commands.md](linux/ubuntu/terminal-commands.md)，apt / dpkg） |
| NextPilot | [nextpilot/](nextpilot/README.md) | bsps 目录（ndt/px4/sitl+qemu）、QEMU 仿真链路、Kconfig 工具链 |
| VS Code | [vscode/](vscode/README.md) | 扩展推荐（通用/C++/嵌入式/Python + 当前工作区已装清单）、推荐设置、项目级推荐 |
| Windows 技巧 | [windows/](windows/README.md) | 文件夹里直接开 cmd/powershell、地址栏与 Win+R 技巧 |
| 理论笔记 | [Theory-Study/](Theory-Study/README.md) | 控制理论（[轨迹规划](Theory-Study/Control-Theory/trajectory-planning.md) + [MATLAB 仿真](Theory-Study/Control-Theory/sim/README.md)，classic / modern / robotic-arm 待补）、基础定义（Physics 有内容、Electricity 待补）；数学目录待建 |

### 编程语言与工具（`Programming-Language/`）

| 主题 | 入口 | 内容 |
|---|---|---|
| Python | [python/](Programming-Language/python/README.md) | 常用库索引、MuJoCo API（第 5 节）、日常随记 |
| C / C++ | [C_Cplusplus/](Programming-Language/C_Cplusplus/README.md) | C 语言语法与官方库（进行中） |
| HTML | [html/](Programming-Language/html/README.md) | 常用标签与用途 |
| MuJoCo XML | [mujoco-xml/](Programming-Language/mujoco-xml/README.md) | MJCF 主要标签与属性写法 |
| YAML | [yaml/](Programming-Language/yaml/README.md) | 语法符号、缩进规则、多行字符串、常见坑 |
| Bash | [bash.md](Programming-Language/CLI/bash.md) | Shell 常用命令速查 |
| CMD / PowerShell / Ubuntu 对照 | [对照表](Programming-Language/CLI/CMD_PowerShell_Ubuntu_命令对照表.md) | 三个平台常用命令对照 |
| Git | [git/](Programming-Language/CLI/git/README.md) | 常用命令速查（PDF）与进阶笔记 |
| Makefile | [makefile/](Programming-Language/CLI/makefile/README.md) | 基础语法 + Windows `mingw32-make` 实战（含可运行示例） |
| pip 镜像源 | [pip/](Programming-Language/CLI/pip/README.md) | 常用 PyPI 镜像源、临时 `-i` 与永久配置 |
| CMake | [cmake/](Programming-Language/CLI/cmake/README.md) | 最小工程、单可执行 / 可执行+库、常用函数与坑（含示例） |
| SCons | [scons/](Programming-Language/CLI/scons/README.md) | `SConstruct` / `SConscript` 写法、常用 API、可运行示例 |
| PowerShell | [powershell/](Programming-Language/CLI/powershell/README.md) | 输出/判断/循环/函数/删除/路径判断，含 `clean.ps1` 示例 |
| Tcl | [tcl/](Programming-Language/CLI/tcl/README.md) | 基本语法、列表与过程、Vivado 常用命令、常见坑 |
| Vim | [vim/](Programming-Language/CLI/vim/README.md) | 三种模式、常用按键、Git 默认编辑器、最小 vimrc |

## 新增主题的做法

1. 语言、命令行工具类放 `notes/Programming-Language/` 下；系统、硬件、工程类放 `notes/` 顶层。
2. 一个主题一个目录，目录内放 `README.md` 作入口，笔记正文和生成的文件（PDF、图片、示例工程）都放进去。
3. 目录名用英文小写短名（如 `bash`、`stm32`、`pcb`），避免中文路径在命令里转义麻烦。
4. 由 HTML / Markdown 生成的 PDF，把源文件一并保留，方便以后修改。
5. 回到本页面的索引表格补一行。
