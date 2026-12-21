# 软件安装记录

记录常用开发软件的**用途 / 版本怎么选 / 安装步骤 / 怎么验证**。以 Windows 为主，Linux 有差异的地方单独标注。

安装包的通用原则：**从官网或官方包管理器拿**；第三方站点只用来了解，别用来下安装包。

## 速查表

| 软件 | 推荐版本 | 干什么用 | 安装方式 |
|---|---|---|---|
| [Python](toolchains.md#python) | 3.11 / 3.12 | 跑脚本、MuJoCo、自动化 | python.org 安装包 或 `winget install Python.Python.3.12` |
| [Git](toolchains.md#git) | 最新稳定 2.x | 版本控制、拉代码 | 官网 Git for Windows |
| [CMake](toolchains.md#cmake) | 3.20 以上（新项目 3.27+） | 生成构建文件（配合 make / VS / Ninja） | 官网 msi 安装包 |
| [Arm GNU Toolchain](toolchains.md#arm-gnu-toolchain) | 13.x rel（arm-none-eabi） | 交叉编译 STM32 等 Cortex-M 裸机程序 | 官方 zip/msi，解压后加 PATH |
| [RT-Thread Env](toolchains.md#rt-thread-env) | Env 2.x（Python 3） | RT-Thread 的命令行开发环境：`scons` 编译、`menuconfig` 配置、`pkgs` 装软件包 | 官网下载 Env 工具（绿色包，自带 Python/SCons/GCC） |
| [MuJoCo](pip-package.md#mujoco) | PyPI 最新稳定版 | 物理仿真、机器人 / 强化学习 | `pip install mujoco` |
| [KiCad](software.md#kicad) | 10.x 稳定版 | 开源 EDA：原理图 + PCB + 封装库 + 3D + SPICE | 官网安装包（或华秋 KiCad 发行版） |

> 版本号会变，这里记的是"选哪个系列"的原则；具体小版本以官网为准。

## 文件索引

| 文件 | 内容 |
|---|---|
| [toolchains.md](toolchains.md) | 工具链与开发环境：Python、Git、CMake、Arm GNU Toolchain、RT-Thread Env |
| [pip-package.md](pip-package.md) | 用 pip 装的 Python 包：MuJoCo |
| [software.md](software.md) | 应用软件：KiCad 等（除工具链、pip 包以外的桌面软件） |
