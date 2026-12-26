# 软件安装记录

记录常用开发软件的**用途 / 版本怎么选 / 安装步骤 / 怎么验证**。以 Windows 为主，Linux / Android 软件单独分目录。

安装包的通用原则：**从官网或官方包管理器拿**；第三方站点只用来了解，别用来下安装包。

## 分类索引

| 目录 | 内容 |
|---|---|
| [toolchains/README.md](toolchains/README.md) | 工具链与开发环境：Python、Git、CMake、Arm GNU Toolchain、RT-Thread Env，以及 USB 驱动（ST-Link / CH340 等） |
| [pip-package/README.md](pip-package/README.md) | 用 pip 安装的 Python 包：MuJoCo |
| [toolkits/README.md](toolkits/README.md) | 工具箱：vscode-profile-sync（VS Code Profile 扩展与快捷键补缺，GUI / 终端两版） |
| [software-for-windows/README.md](software-for-windows/README.md) | Windows 应用软件：KiCad 等 |
| [software-for-linux/README.md](software-for-linux/README.md) | Linux 应用软件（待补） |
| [software-for-android/README.md](software-for-android/README.md) | Android 应用软件（待补） |

## 软件速查表

| 软件 | 推荐版本 | 干什么用 | 安装方式 |
|---|---|---|---|
| [Python](toolchains/README.md#python) | 3.11 / 3.12 | 跑脚本、MuJoCo、自动化 | python.org 安装包 或 `winget install Python.Python.3.12` |
| [Git](toolchains/README.md#git) | 最新稳定 2.x | 版本控制、拉代码 | 官网 Git for Windows |
| [CMake](toolchains/README.md#cmake) | 3.20 以上（新项目 3.27+） | 生成构建文件（配合 make / VS / Ninja） | 官网 msi 安装包 |
| [Arm GNU Toolchain](toolchains/README.md#arm-gnu-toolchain) | 13.x rel（arm-none-eabi） | 交叉编译 STM32 等 Cortex-M 裸机程序 | 官方 zip/msi，解压后加 PATH |
| [RT-Thread Env](toolchains/README.md#rt-thread-env) | Env 2.x（Python 3） | RT-Thread 命令行开发环境：`scons` 编译、`menuconfig` 配置、`pkgs` 装软件包 | 官网下载 Env 工具（绿色包，自带 Python / SCons / GCC） |
| [USB 驱动（ST-Link / CH340 等）](toolchains/README.md#usb-驱动) | 以官网最新为准 | 调试器、USB 转串口芯片（CH340 / CP210x / FTDI / J-Link 等）的驱动 | 芯片厂商官网下载 |
| [MuJoCo](pip-package/README.md#mujoco) | PyPI 最新稳定版 | 物理仿真、机器人 / 强化学习 | `pip install mujoco` |
| [KiCad](software-for-windows/README.md#kicad) | 10.x 稳定版 | 开源 EDA：原理图 + PCB + 封装库 + 3D + SPICE | 官网安装包（或华秋 KiCad 发行版） |

> 版本号会变，这里记的是"选哪个系列"的原则；具体小版本以官网为准。

## 维护约定

- **工具链 / 开发环境**（编译器、构建工具、运行时）：放 `toolchains/`，写一节并更新它的 README。
- **pip 包**（Python 库）：放 `pip-package/`。
- **工具箱**（自己写的小工具 / 脚本集）：放 `toolkits/<工具名>/`，每个工具自带 README。
- **桌面应用软件**：按平台放 `software-for-windows/`、`software-for-linux/`、`software-for-android/`。
- 每款软件基本按「干什么用 / 选哪个版本 / 怎么装 / 怎么验证 / 注意」写；新增后记得回到本页的「分类索引」和「软件速查表」各补一行。
