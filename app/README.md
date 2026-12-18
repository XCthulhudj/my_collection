# 软件安装记录

记录常用开发软件的**用途 / 版本怎么选 / 安装步骤 / 怎么验证**。以 Windows 为主，Linux 有差异的地方单独标注。

安装包的通用原则：**从官网或官方包管理器拿**；第三方站点只用来了解，别用来下安装包。

## 速查表

| 软件 | 推荐版本 | 干什么用 | 安装方式 |
|---|---|---|---|
| [Python](#python) | 3.11 / 3.12 | 跑脚本、MuJoCo、自动化 | python.org 安装包 或 `winget install Python.Python.3.12` |
| [Git](#git) | 最新稳定 2.x | 版本控制、拉代码 | 官网 Git for Windows |
| [CMake](#cmake) | 3.20 以上（新项目 3.27+） | 生成构建文件（配合 make / VS / Ninja） | 官网 msi 安装包 |
| [Arm GNU Toolchain](#arm-gnu-toolchain) | 13.x rel（arm-none-eabi） | 交叉编译 STM32 等 Cortex-M 裸机程序 | 官方 zip/msi，解压后加 PATH |
| [RT-Thread Env](#rt-thread-env) | Env 2.x（Python 3） | RT-Thread 的命令行开发环境：`scons` 编译、`menuconfig` 配置、`pkgs` 装软件包 | 官网下载 Env 工具（绿色包，自带 Python/SCons/GCC） |
| [MuJoCo](#mujoco) | PyPI 最新稳定版 | 物理仿真、机器人 / 强化学习 | `pip install mujoco` |
| [KiCad](#kicad) | 10.x 稳定版 | 开源 EDA：原理图 + PCB + 封装库 + 3D + SPICE | 官网安装包（或华秋 KiCad 发行版） |

> 版本号会变，这里记的是"选哪个系列"的原则；具体小版本以官网为准。

---

## Python

**干什么用：** 脚本自动化、数据处理，也是 MuJoCo、SCons、部分构建/测试工具的运行环境。

**选哪个版本：**

- **3.11 / 3.12**：生态最稳，主流库都有预编译 wheel，推荐。
- **3.13+**：太新的版本，部分科学计算库可能还没有 wheel，装的时候会现场编译（要装编译器，很慢）。新手别急。
- 不要用 Windows 应用商店版做开发（路径和被沙盒化，容易出莫名其妙的权限问题）。

**安装（Windows）：**

1. 官网 <https://www.python.org/downloads/windows/> 下 `Windows installer (64-bit)`；
2. 安装第一屏**务必勾选 `Add python.exe to PATH`**；
3. 选 `Customize installation` 时保留 `pip`、`py launcher`。

也可以用 winget：

```powershell
winget install Python.Python.3.12
```

**验证：**

```powershell
python --version      # Python 3.12.x
pip --version
```

**常用配置：**

```powershell
# 国内 pip 镜像（一次性使用）
& $py -m pip install mujoco -i https://pypi.tuna.tsinghua.edu.cn/simple

# 推荐把环境放固定位置，所有项目共用一个，省得每处都装一遍
python -m venv C:\Users\.venvs\ai_env
C:\Users\.venvs\ai_env\Scripts\Activate.ps1   # 若被策略拦，先 Set-ExecutionPolicy -Scope Process Bypass
```

用固定虚拟环境的好处：换项目不用重装，也不会污染全局解释器。本机就是 `C:\Users\.venvs\ai_env`（Python 3.13 + mujoco + pymupdf）。

> 若某个包在新版本 Python 上装不上，再单独建 3.11/3.12 的虚拟环境，别退回去用全局。

## Git

**干什么用：** 版本控制，管代码、看提交历史、和 GitHub / Gitee 同步。

**选哪个版本：** 官网 **Git for Windows** 最新稳定版即可；64 位系统选 `64-bit Git for Windows Setup`。要绿色版就下 `PortableGit`。

**安装要点（安装向导里几个关键选择）：**

| 选项 | 建议 |
|---|---|
| 默认编辑器 | 熟悉哪个选哪个，不熟悉就选 VS Code / Notepad++ |
| `PATH environment` | 选 **Git from the command line and also from 3rd-party software** |
| HTTPS transport | 用默认的 OpenSSL |
| 换行符 | **Checkout Windows-style, commit Unix-style**（`core.autocrlf=true`） |
| 终端 | 默认 MinTTY 即可 |

**装完必做的三件事：**

```powershell
git --version
git config --global user.name "你的名字"
git config --global user.email "you@example.com"
git config --global init.defaultBranch main      # 新仓库默认分支叫 main
```

**验证：** `git config --global --list`。

> 国内访问 GitHub 慢属于网络问题，别乱改 hosts；需要镜像时注意镜像站的可信度。

## CMake

**干什么用：** 跨平台**构建生成器**——读 `CMakeLists.txt` 生成 Ninja / Makefile / Visual Studio 工程，再由后者编译。本身不编译代码。

**选哪个版本：**

- **3.20 以上**基本能满足现代项目；新项目建议 3.27+。
- 注意 **CMake 4.x 不再兼容 `cmake_minimum_required(VERSION < 3.5)` 的老工程**，跑老代码报错时可以装 3.31 LTS 或把版本号改到 3.5+。
- Windows 装 x64 安装包，自带 `cmake-gui`。

**安装：**

1. 官网 <https://cmake.org/download/> 下 `cmake-<版本>-windows-x86_64.msi`；
2. 安装时选 **Add CMake to the system PATH for all users**（或 current user）；
3. 已有 VS 的话，也可以在 VS Installer 里勾"使用 C++ 的桌面开发"顺带装。

```powershell
winget install Kitware.CMake
```

**验证：**

```powershell
cmake --version
```

**基本用法：**

```powershell
cmake -S . -B build          # 配置
cmake --build build          # 编译
```

详见 [CMake 笔记](../notes/Programming-Language/CLI/cmake/README.md)。

## Arm GNU Toolchain

**干什么用：** 在 Windows 上交叉编译 ARM Cortex-M 裸机程序（STM32、GD32 等）。生成的是 `.elf` / `.bin` / `.hex`，需要另外烧录。

**选哪个版本：**

- 选 **`arm-none-eabi`** 目标（bare-metal），下载页里通常写作 *AArch32 bare-metal target (arm-none-eabi)*；
- 版本用较新的 `13.x rel1` 一类即可，太老可能不支持新芯片；
- **别下错**：`arm-none-linux-gnueabihf` 是编译 Linux 用户态程序的，用在裸机上会缺库；
- 装 x86_64 Windows 的包（主机是 Windows），不是 aarch64。

**安装（用压缩包最省事）：**

1. 在 <https://developer.arm.com/downloads/-/arm-gnu-toolchain-downloads> 找 `arm-gnu-toolchain-<版本>-mingw-w64-x86_64-arm-none-eabi.zip`；
2. 解压到无空格路径，例如 `D:\Tools\arm-gnu-toolchain\`；
3. 把 `...\bin` 加进 PATH：

```powershell
# 当前用户永久生效
[Environment]::SetEnvironmentVariable(
    "Path",
    [Environment]::GetEnvironmentVariable("Path", "User") + ";D:\Tools\arm-gnu-toolchain\bin",
    "User")
```

**验证**（要重开终端让 PATH 生效）：

```powershell
arm-none-eabi-gcc --version
arm-none-eabi-gdb --version
arm-none-eabi-size --version
```

**配套工具：** `arm-none-eabi-objcopy`（转 bin/hex）、`arm-none-eabi-size`（看 flash/ram 占用）、`arm-none-eabi-objdump`（反汇编）。

## RT-Thread Env

**干什么用：** RT-Thread 官方的一体化命令行开发环境（绿色包，解压即用）。里面打包好了 `scons`、Python、ARM GCC 交叉编译器和 `kconfiglib`，主要干三件事：

| 命令 | 作用 |
|---|---|
| `scons` / `scons -j10` | 按当前 BSP 的 `SConstruct` / `SConscript` 编译工程，产出 `.elf` / `.bin` |
| `menuconfig` | 图形化配置界面（Kconfig），改完生成 `.config` 和 `rtconfig.h` |
| `pkgs --update` | 拉取 / 更新软件包（在线包管理） |

所以它本质上是**"RT-Thread 版的构建 + 配置工具链"**。NextPilot 这类基于 RT-Thread 的项目也是靠它编的，例如 `bsps/sitl/qemu` 里的 `scons -j10`（见 [NextPilot 笔记](../notes/nextpilot/README.md)）。

**选哪个版本：** Env 的版本和 Python 版本是绑定的，必须和 RT-Thread 内核版本对上，否则 `scons` / `menuconfig` 会直接报语法错或模块找不到。

| Env 版本 | Python | RT-Thread 适用情况 |
|---|---|---|
| Env 1.2.3 | Python 2 | 较早期版本 |
| Env 1.5.x | Python 2 | RT-Thread 5.1.0 及以前版本 |
| Env 2.x | Python 3 | RT-Thread 5.1.0 之后及 master |

为什么不能混：Env 内置的 `scons`、`kconfiglib`、菜单脚本都是 Python 代码，Python 2 和 Python 3 的语法、字符串处理、依赖模块不兼容。拿 Env 1.5.x 去编 5.1.0 之后的源码（或反过来）常见两类症状：`SyntaxError`、`ModuleNotFoundError`、menuconfig 打不开或打开后选项错乱。

**选型建议：**

- 新工程 / 拉 master 分支：直接用 **Env 2.x**；
- 维护老工程（≤ RT-Thread 5.1.0）：用 **Env 1.5.x**；
- 记不清内核版本时，先看工程目录 `rtthread.h` 里的版本号，再决定 Env 版本。

**安装与使用：**

1. 官网下载 Env 工具包（绿色版）解压，例如 `D:\Tools\env`；
2. 双击 `env.exe`（或在工程目录右键「ConEmu Here」）打开它的终端，**所有命令都在这个终端里敲**；
3. `cd` 到 BSP 目录（如 `bsp\stm32\stm32f427-xxx`），执行 `menuconfig` 配置、`scons -j10` 编译。

**验证：**

```text
scons --version          # 能打印 SCons 版本
python --version         # Env 自带的 Python 版本（2.x 或 3.x）
menuconfig               # 能正常打开配置界面
```

**注意：**

- **别和自己另装的 Python（如 `C:\Users\.venvs\ai_env`）混用**：Env 的脚本依赖它自带的解释器和包，混着用容易出现"pip 装了但 Env 找不到"的情况；
- `menuconfig` 在 Windows 上依赖 `curses`（用的是 Env 内置的 `windows-curses`），如果是自己配的 Python 环境跑 kconfiglib，需要 `pip install windows-curses`；
- Env 里的 GCC 版本较老，编新版芯片或需要 C++17 时，可以改成用自己装的 [Arm GNU Toolchain](#arm-gnu-toolchain)，在 `rtconfig.py` 里指定工具链前缀与路径。

## MuJoCo

**干什么用：** 物理仿真引擎（DeepMind 开源），常用于机器人控制、强化学习、倒立摆 / 机械臂这类仿真验证。

**选哪个版本：**

- 直接用 PyPI 的最新稳定版，包名 `mujoco`，`pip` 会自动匹配 Python 版本；
- 新版本对 Python 版本有要求（3.11+ 支持较好），装之前看 PyPI 页面上的 **Requires** 一行；
- 只跑无图形界面的仿真（训练、服务器）可以装轻量包 `mujoco-core`，不带 Studio 和 OpenGL 依赖。

**安装：**

```powershell
# 用固定的虚拟环境（本机是 C:\Users\.venvs\ai_env）
$py = "C:\Users\.venvs\ai_env\Scripts\python.exe"
& $py -m pip install mujoco

# 没有现成环境时先建一个
python -m venv C:\Users\.venvs\ai_env
```

**验证：**

```powershell
& $py -c "import mujoco; print(mujoco.__version__)"
& $py -m mujoco.viewer          # 打开查看器（需要 OpenGL）
```

**注意：**

- 可视化依赖 OpenGL / GLFW，远程桌面或虚拟机里可能报错；纯训练不需要 viewer，用无头模式即可；
- 想跟 MuJoCo 的模型文件打交道，学一下 XML（MJCF），比写代码还重要；
- 仿真里做倒立摆建模，可参考收藏的 [倒立摆建模教程](../websites.md)。

## KiCad

**干什么用：** 免费开源的 PCB 设计软件（GPLv3），原理图 + PCB + 符号/封装库 + 3D 预览 + SPICE 集成在一起。适合 STM32 / 嵌入式开发板、开源硬件、个人和小批量打样。

- 工程文件是**文本格式**（`.kicad_sch` / `.kicad_pcb`），可以用 Git 管理看 diff；
- 自带 `kicad-cli`，能命令行批量导出 Gerber / STEP / BOM、跑 DRC，方便接脚本；
- 国内可以用 **华秋 KiCad 发行版**（下载快），配合嘉立创插件一键出生产文件、下打样单。

**选哪个版本：**

- 装 **10.x 稳定版**（2026 年 3 月发布 10.0，当前主线）；
- 9.x 仍可用，老项目不急着升；
- **11.0 目前只有 RC**，不建议当主力；
- 国内下载慢就用 [华秋 KiCad 发行版](https://kicad.eda.cn/docs/posts/KiCad-10.0.5-Release.html)（基于官方、下载快）。

**安装（Windows）：**

1. 官网 <https://www.kicad.org/download/> 下 Windows 64 位安装包；
2. 安装时保持勾选**安装符号库 / 封装库**（体积大，但省得以后自己配）；
3. 装完在 `Plugin and Content Manager` 里装**嘉立创 KiCad 插件**，用于导出 Gerber / BOM、跳转打样下单；
4. 需要中文界面：`Preferences → Language → 简体中文`（部分版本需重启）。

**验证：**

```powershell
kicad-cli --version                 # 命令行可用（若不在 PATH，去安装目录 bin 下找）
```

```text
打开 KiCad → 新建工程 → 原理图放一个元件 → 更新 PCB → 能正常跑起来就 OK
```

**注意：**

- 官方库很大，装完 C 盘会占几个 GB，仓促装完记得确认库目录在 `Preferences → Configure Paths` 里都是对的；
- 跟公司里跑 Altium 的项目协同时，KiCad 不能直接替代 AD；工程统一用什么就随什么；
- 只是做简单两层板、想最快下单，立创 EDA 上手更快；要做复杂点的多层板、想用 Git 管工程，KiCad 更合适；
- 打样前一定跑一次 DRC，特别是线宽、间距、过孔、孤立焊盘这几项。

---

## 装完统一检查

```powershell
$py = "C:\Users\.venvs\ai_env\Scripts\python.exe"

& $py --version
git --version
cmake --version
arm-none-eabi-gcc --version
& $py -c "import mujoco; print(mujoco.__version__)"
```

任何一条提示"不是内部或外部命令"，基本都是 **PATH 没配好**：改完 PATH 必须**重开终端**，PowerShell 里也可以先 `$env:Path = [Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [Environment]::GetEnvironmentVariable("Path","User")` 临时刷新。
