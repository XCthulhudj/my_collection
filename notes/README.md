# 笔记与教程

`notes/` 下按大类分目录，每个大类、每个主题目录都有 `README.md` 做入口。目前分五类：软件使用、编程语言与工具、推荐配置、快捷键、理论笔记。

> **说明：有些笔记里的资源不在仓库里，需要点外部链接打开 / 下载。** 体积大的文件（如 VS Code 离线扩展包 `.vsix`、模板 ZIP）不放进 Git，改为挂在 Netlify 的在线页上，仓库里只保留链接：
>
> - **VS Code 扩展离线安装包（22 个 `.vsix`）**：在线下载页 [扩展补给站 — 22 个 VS Code 离线扩展包](https://6b2b7eef4a76f03d01126ff4--gleaming-smakager-0410cc.netlify.app/)，入口在 [vscode-extension/README.md](Recommended-Configurations/vscode-extension/README.md) 第 11 节；
> - **工作区三件套模板（`AGENTS.md` / `CONTEXT.md` / `STAGE.md` 与整套 ZIP）**：在线页 [工作区三件套 — 给 AI 的通用项目约束模板](https://6b263a22a7b5f66f8f2c2d6c--quiet-granita-a1e5b9.netlify.app/)，入口在 [agents-constraint-template/README.md](Recommended-Configurations/agents-constraint-template/README.md)。
>
> 这两个链接都带 `...--` 前缀，是 Netlify 的 deploy preview 地址，重新部署后可能变化；换了地址要同步更新对应 README。

## 大类入口

| 大类 | 入口 | 说明 |
|---|---|---|
| 软件使用 | [How2Use-Software/README.md](How2Use-Software/README.md) | 具体软件 / 项目怎么用 |
| 编程语言与工具 | [Programming-Language/README.md](Programming-Language/README.md) | 语言笔记 + [CLI/](Programming-Language/CLI/README.md) 命令行与构建工具 |
| 推荐配置 | [Recommended-Configurations/README.md](Recommended-Configurations/README.md) | 编辑器 / 工具推荐配置 |
| 快捷键 | [Shortcut-Key/README.md](Shortcut-Key/README.md) | 各软件 / 系统的快捷键与操作技巧 |
| 理论笔记 | [Theory-Study/README.md](Theory-Study/README.md) | 公式推导与图示为主的笔记 |

## 目录结构

```text
notes/
├── How2Use-Software/              # 软件使用：具体软件 / 项目怎么用
│   └── nextpilot/                 # NextPilot bsps 目录与 QEMU 仿真
├── Programming-Language/          # 编程语言与工具
│   ├── arm-startup/               # 读懂 STM32 启动文件（汇编）
│   ├── C_Cplusplus/               # C / C++（进行中）
│   ├── html/                      # HTML 常用标签
│   ├── mujoco-xml/                # MJCF 模型标签与属性
│   ├── python/                    # Python 常用库 + MuJoCo API（含 picture/）
│   │   ├── pip/                   # PyPI 镜像源（临时 -i / 永久配置）
│   │   └── pyenv-linux/           # pyenv 多版本 Python 环境管理
│   ├── yaml/                      # YAML 语法与常见坑
│   └── CLI/                       # 命令行 / 构建工具
│       ├── bash/                  # Shell 常用命令 + Ubuntu 终端命令（apt / dpkg）
│       ├── cmd/                   # CMD 笔记：set /p、choice、timeout 等批处理片段
│       ├── CMD_PowerShell_Ubuntu_命令对照表.md  (+.pdf)
│       ├── cmake/                 # CMake 笔记 + example-basic / example-lib
│       ├── git/                   # Git 常用命令（PDF + HTML 源）+ 进阶笔记
│       ├── makefile/              # 基础 + Windows mingw32-make + example-windows / example-linux
│       ├── nano/                  # nano 编辑器（空，待补）
│       ├── powershell/            # PowerShell 基础 + usually-used.md + examples/
│       ├── scons/                 # SCons 写法 + example/
│       ├── tcl/                   # Tcl 基础 + Vivado 命令
│       └── vim/                   # Vim 模式、常用按键、最小 vimrc
├── Recommended-Configurations/    # 推荐配置
│   ├── agents-constraint-template/ # 工作区三件套：AGENTS.md / CONTEXT.md / STAGE.md 模板（在线版）
│   └── vscode-extension/          # VS Code 扩展推荐与推荐设置（离线包在线下载）
├── Shortcut-Key/                  # 快捷键与操作技巧
│   ├── lceda-pro/                 # 嘉立创 EDA 专业版快捷键（空，待补）
│   ├── linux/ubuntu/              # Ubuntu 桌面快捷键（PNG + PDF）
│   ├── vscode/                    # VS Code 快捷键（空，待补）
│   └── windows/                   # Windows 使用技巧
└── Theory-Study/                  # 理论笔记
    ├── English-words.md           # 常见斜杠符号的英文读法
    ├── Basic-Defination/          # 力、电等基础定义（Electricity 待补）
    ├── Control-Theory/            # 经典 / 现代 / 机械臂 / 轨迹规划 + sim/ MATLAB
    └── Mathematics/               # Practical-Mathematics / Signal-Analysis（待建，尚未建目录）
```

## 主题索引

### 1. 软件使用（`How2Use-Software/`）

| 主题 | 入口 | 内容 |
|---|---|---|
| NextPilot | [nextpilot/](How2Use-Software/nextpilot/README.md) | `bsps/` 目录（ndt / px4 / sitl + qemu）、QEMU 仿真链路与运行方式、Kconfig / menuconfig 工具链、阅读顺序、常见问题 |

### 2. 编程语言（`Programming-Language/`）

| 主题 | 入口 | 内容 |
|---|---|---|
| ARM 启动汇编 | [arm-startup/](Programming-Language/arm-startup/README.md) | 读 `startup_stm32f427xx.s`：汇编器指示 vs CPU 指令、寄存器与调用约定、向量表、Reset_Handler、`.data/.bss` 搬运、`__libc_init_array`、常见坑与练习 |
| C / C++ | [C_Cplusplus/](Programming-Language/C_Cplusplus/README.md) | C 语法 / 官方库（`stdlib.h` 的 `strtol` 等），C++ 语法 / 官方库（进行中） |
| HTML | [html/](Programming-Language/html/README.md) | 常用标签速查（`span`、`p`、`h1`~`h6`、语义化标签…）与 `div` / `span` 区别 |
| MuJoCo XML | [mujoco-xml/](Programming-Language/mujoco-xml/README.md) | MJCF 主要标签：`model` / `option`、视觉与材质（texture / mesh）、`default` 继承、`worldbody`、`actuator` 及源码示例 |
| Python | [python/](Programming-Language/python/README.md) | 常用库索引（math、numpy、pandas、struct、mujoco、OpenCV、PyTorch、socket、requests、threading、json、pathlib、PyQt6…）、MuJoCo API、综合示例（`co2_gantry`）、日常随记；配图在 `picture/` |
| pip 镜像源 | [pip/](Programming-Language/python/pip/README.md) | 常用 PyPI 镜像源、临时 `-i`、永久配置、恢复官方源 |
| pyenv（Linux） | [pyenv-linux/](Programming-Language/python/pyenv-linux/README.md) | pyenv 安装、依赖包、`pyenv install`、`pyenv versions`、`pyenv global` / `shell` 等用法 |
| YAML | [yaml/](Programming-Language/yaml/README.md) | 语法符号速查、三种基本结构、缩进规则、`\|` / `>` 多行字符串、文档分隔、设备树 binding 示例、锚点引用、常见坑、与 JSON 的关系 |

### 3. 命令行与构建工具（`Programming-Language/CLI/`）

| 主题 | 入口 | 内容 |
|---|---|---|
| Bash | [bash/](Programming-Language/CLI/bash/README.md) | Linux Shell 常用命令速查：重定向与管道、文件、查找过滤（grep / find / sed / awk）、权限、进程、网络、压缩、开发相关命令 |
| Ubuntu 终端命令 | [bash/terminal-commands.md](Programming-Language/CLI/bash/terminal-commands.md) | apt / dpkg 表格：查看已安装包、安装历史、手动安装的包、两者关系与命令对照 |
| CMD | [cmd/README.md](Programming-Language/CLI/cmd/README.md) | 批处理小片段：`set /p` 键盘输入、`choice` 选项、`timeout /nobreak` 等待 |
| CMD / PowerShell / Ubuntu 对照 | [对照表](Programming-Language/CLI/CMD_PowerShell_Ubuntu_命令对照表.md) | cmd / PowerShell / bash 常用命令对照（同目录有 PDF） |
| Git | [git/](Programming-Language/CLI/git/README.md) | 常用命令速查（PDF + HTML 源）、进阶笔记（分支 / 远程 / fetch-pull-push / log / diff / reset / stash / merge / rebase / cherry-pick / tag）、修改中间的本地提交 |
| Makefile | [makefile/](Programming-Language/CLI/makefile/README.md) | 学习笔记、Windows `mingw32-make` 实战、可运行示例 `example-windows/` 与 Linux 示例 `example-linux/` |
| CMake | [cmake/](Programming-Language/CLI/cmake/README.md) | 最小工程、单可执行 / 可执行 + 库两种结构（`example-basic/`、`example-lib/`）、命令与函数速查、常见坑 |
| SCons | [scons/](Programming-Language/CLI/scons/README.md) | `SConstruct` / `SConscript` 写法、常用 API、增量构建签名、与 Makefile / CMake 对照、示例 `example/` |
| nano | [nano/](Programming-Language/CLI/nano/README.md) | 空文件（待补） |
| PowerShell | [powershell/](Programming-Language/CLI/powershell/README.md) | 执行策略与编码、输出 / 判断 / 循环 / 函数 / 删除 / 路径判断、清理脚本示例 `examples/`、常用命令速记 `usually-used.md` |
| Tcl | [tcl/](Programming-Language/CLI/tcl/README.md) | 基本语法、列表与过程、Vivado 常用命令、自动创建 Zynq 工程 |
| Vim | [vim/](Programming-Language/CLI/vim/README.md) | 三种模式、常用操作、Git 默认编辑器、最小 `~/.vimrc`、与 VS Code 的区别 |

### 4. 推荐配置（`Recommended-Configurations/`）

| 主题 | 入口 | 内容 |
|---|---|---|
| VS Code 扩展推荐 | [vscode-extension/](Recommended-Configurations/vscode-extension/README.md) | 按用途分组的扩展清单（通用 / C++ 与构建 / 嵌入式 / Python）、EditorConfig 说明、推荐 `settings.json`、项目级 `.vscode/extensions.json`、注意事项、当前工作区已装的 22 个扩展（离线安装包在线下载：[扩展补给站](https://6b2b7eef4a76f03d01126ff4--gleaming-smakager-0410cc.netlify.app/)） |
| 工作区三件套 | [agents-constraint-template/](Recommended-Configurations/agents-constraint-template/README.md) | 给 AI 的通用项目约束模板：`AGENTS.md` / `CONTEXT.md` / `STAGE.md` 的[在线版](https://6b263a22a7b5f66f8f2c2d6c--quiet-granita-a1e5b9.netlify.app/)与整套 ZIP 下载 |

### 5. 快捷键与操作技巧（`Shortcut-Key/`）

| 主题 | 入口 | 内容 |
|---|---|---|
| Ubuntu 桌面快捷键 | [linux/ubuntu/](Shortcut-Key/linux/ubuntu/README.md) | GNOME 窗口 / 工作区 / 终端 / 文件管理器 / 截图快捷键（配 PNG + PDF，A4 单页） |
| Windows 使用技巧 | [windows/](Shortcut-Key/windows/README.md) | 资源管理器地址栏 `Alt + D` 直接开当前目录的命令行、其他打开方式、Win + R 技巧 |
| 嘉立创 EDA 专业版 | [lceda-pro/README.md](Shortcut-Key/lceda-pro/README.md) | 空文件（待补） |
| VS Code 快捷键 | [vscode/README.md](Shortcut-Key/vscode/README.md) | 空文件（待补） |

### 6. 理论笔记（`Theory-Study/`）

| 主题 | 入口 | 内容 |
|---|---|---|
| 基础定义 | [Basic-Defination/](Theory-Study/Basic-Defination/) | [Physics.md](Theory-Study/Basic-Defination/Physics.md)：转动惯量、角动量守恒、旋转形式的牛顿第二定律、刚度（配图）；`Electricity.md` 待补 |
| 控制理论 | [Control-Theory/](Theory-Study/Control-Theory/) | [trajectory-planning.md](Theory-Study/Control-Theory/trajectory-planning.md)：五次多项式、梯形速度、七段 S 曲线、直线 / 圆弧插补、速度前瞻；[sim/](Theory-Study/Control-Theory/sim/README.md) MATLAB 程序与自检；`classic.md`、`modern.md`、`robotic-arm.md` 待补 |
| 英语 / 符号读法 | [English-words.md](Theory-Study/English-words.md) | 常见斜杠符号的英文读法（Slash / Backslash / Double slash 等） |
| 数学 | — | `Practical-Mathematics/`、`Signal-Analysis/` 目录待建 |

## 空占位与待补

| 位置 | 状态 |
|---|---|
| `notes/Programming-Language/CLI/nano/README.md` | 0 字节，待补 |
| `notes/Shortcut-Key/lceda-pro/README.md` | 0 字节，待补 |
| `notes/Shortcut-Key/vscode/README.md` | 0 字节，待补 |
| `notes/Theory-Study/Basic-Defination/Electricity.md` | 0 字节，待补 |
| `notes/Theory-Study/Control-Theory/classic.md`、`modern.md`、`robotic-arm.md` | 0 字节，待补 |
| `notes/Theory-Study/Mathematics/` | 目录尚未创建 |
| `notes/Programming-Language/C_Cplusplus/` | 进行中（C 语法 / 官方库） |

## 新增主题的做法

1. 先选大类：软件怎么用放 `How2Use-Software/`，语言 / 命令行 / 构建工具放 `Programming-Language/`，推荐配置放 `Recommended-Configurations/`，快捷键放 `Shortcut-Key/`，理论推导放 `Theory-Study/`。
2. 一个主题一个目录，目录内放 `README.md` 作入口，正文、生成的 PDF / 图片、示例工程都放同一目录。
3. 目录名用英文小写短名（如 `cmake`、`ubuntu`），避免中文路径转义麻烦。
4. 由 HTML / Markdown 生成的 PDF / 图片，把源文件一并保留，方便以后修改。
5. 大文件（扩展包、模板压缩包等）不要放仓库，挂在外部链接（如 Netlify）上，在 README 里写明链接，并写进本页开头的外部链接说明。
6. 回到本页面的索引表格补一行。
