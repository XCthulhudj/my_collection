# 工具链与开发环境

[← 返回软件安装记录](../README.md)

记录开发工具链与运行环境的**用途 / 版本怎么选 / 安装步骤 / 怎么验证**。以 Windows 为主，Linux 有差异的地方单独标注。

安装包的通用原则：**从官网或官方包管理器拿**；第三方站点只用来了解，别用来下安装包。

## 速查表

| 软件 | 推荐版本 | 干什么用 | 安装方式 |
|---|---|---|---|
| [Python](#python) | 3.11 / 3.12 | 跑脚本、MuJoCo、自动化 | python.org 安装包 或 `winget install Python.Python.3.12` |
| [Git](#git) | 最新稳定 2.x | 版本控制、拉代码 | 官网 Git for Windows |
| [CMake](#cmake) | 3.20 以上（新项目 3.27+） | 生成构建文件（配合 make / VS / Ninja） | 官网 msi 安装包 |
| [Arm GNU Toolchain](#arm-gnu-toolchain) | 13.x rel（arm-none-eabi） | 交叉编译 STM32 等 Cortex-M 裸机程序 | 官方 zip/msi，解压后加 PATH |
| [RT-Thread Env](#rt-thread-env) | Env 2.x（Python 3） | RT-Thread 的命令行开发环境：`scons` 编译、`menuconfig` 配置、`pkgs` 装软件包 | 官网下载 Env 工具（绿色包，自带 Python/SCons/GCC） |

> 版本号会变，这里记的是"选哪个系列"的原则；具体小版本以官网为准。
>
> 用 pip 装的 Python 包（MuJoCo 等）见 [pip-package/README.md](../pip-package/README.md)；KiCad 见 [software-for-windows/README.md](../software-for-windows/README.md)，总索引见 [../README.md](../README.md)。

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

项目统一使用仓库根目录下的 `.venv`（解释器 `.venv\Scripts\python.exe`，已在 `.gitignore` 中忽略，不入库），不要用全局解释器。

```powershell
# 在仓库根目录创建项目虚拟环境
python -m venv .venv
.venv\Scripts\Activate.ps1   # 若被策略拦，先 Set-ExecutionPolicy -Scope Process Bypass

$py = ".venv\Scripts\python.exe"

# 国内 pip 镜像（一次性使用）
& $py -m pip install mujoco -i https://pypi.tuna.tsinghua.edu.cn/simple
```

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

**装完必做的几件事：**

```powershell
git --version
git config --global user.name "你的名字"
git config --global user.email "you@example.com"
git config --global init.defaultBranch main      # 新仓库默认分支叫 main
```

**走了代理的话，再配一下代理端口**（端口换成自己代理软件的 HTTP 端口；本机系统代理当前是 `127.0.0.1:7897`）：

```powershell
git config --global http.proxy http://127.0.0.1:7897
git config --global https.proxy http://127.0.0.1:7897

# 以后不用代理了，取消掉
git config --global --unset http.proxy
git config --global --unset https.proxy
```

**验证：** `git config --global --list`（单独看代理配置：`git config --global --get http.proxy`）。

**凭据保存（credential.helper）：** HTTPS 推拉要用户名和密码 / token，不配助手就每次都问。

| 配置 | 存在哪 | 说明 |
|---|---|---|
| 不配 | — | 每次都要输 |
| `store` | `~/.git-credentials`（Windows：`%USERPROFILE%\.git-credentials`） | 明文、永久 |
| `cache` | 内存 | 默认 15 分钟，可 `cache --timeout=3600` |
| `manager` | Windows 凭据管理器 | Git for Windows 默认，加密 |

```powershell
git config --global credential.helper store                  # 明文存文件
git config --global credential.helper "cache --timeout=3600" # 或内存缓存
git config --show-origin --get-all credential.helper          # 看当前生效的配置来自哪个文件
```

> WSL2 里用 apt 装的 Git 默认没配 helper，配置也独立于 Windows（`/home/<用户>/.gitconfig` 和 `C:\Users\<用户名>\.gitconfig` 是两份），所以一开始 `git config --list` 只有 `user.name` / `user.email`、每次 push 都要输密码；在上面命令前加 `git config --global` 就是给 WSL 配。`store` 是明文，别同步 / 提交，用最小权限的 token；不想落盘就改用 SSH 密钥。
>
> 国内访问 GitHub 慢属于网络问题，别乱改 hosts；需要镜像时注意镜像站的可信度。

**SSH 密钥（免输账号密码，推荐）：**

> `ssh-keygen` / `ssh` 在 **Git Bash** 里一定有；PowerShell 里要有 `ssh` 命令，得装 Windows 的 OpenSSH 客户端，或把 Git 的 `usr\bin` 加进 PATH。

1. 生成密钥（Git Bash 或 PowerShell）：

```powershell
ssh-keygen -t ed25519 -C "you@example.com"
# 一路回车：默认存 ~/.ssh/id_ed25519；可设密钥口令，不设也能用
```

2. 把公钥 `id_ed25519.pub`（**不是** id_ed25519）贴到 GitHub：Settings → SSH and GPG keys → New SSH key：

```powershell
Get-Content $env:USERPROFILE\.ssh\id_ed25519.pub     # Git Bash：cat ~/.ssh/id_ed25519.pub
```

3. 测试连接（第一次会问 yes/no，输 `yes`）：

```powershell
ssh -T git@github.com
```

4. 仓库地址换成 SSH：

```powershell
git remote -v                                    # 先看当前是什么地址
git remote set-url origin git@github.com:<用户名>/<仓库>.git
```

- WSL2 里要自己再生成一份（`/home/<用户>/.ssh/id_ed25519`），和 Windows 的 `C:\Users\<用户>\.ssh` 不通用，也要把 WSL 的公钥加到 GitHub。
- 设了密钥口令又不想每次输，可以起 ssh-agent 缓存：Git Bash 里 `eval "$(ssh-agent -s)"` 再 `ssh-add ~/.ssh/id_ed25519`；PowerShell 则用系统 OpenSSH 的 `ssh-agent` 服务（管理员）`Set-Service ssh-agent -StartupType Automatic; Start-Service ssh-agent; ssh-add $env:USERPROFILE\.ssh\id_ed25519`。
- SSH 不受上面 `http.proxy` / `https.proxy` 影响，要走代理得在 `~/.ssh/config` 里单独配。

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

详见 [CMake 笔记](../../notes/Programming-Language/CLI/cmake/README.md)。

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

所以它本质上是**"RT-Thread 版的构建 + 配置工具链"**。NextPilot 这类基于 RT-Thread 的项目也是靠它编的，例如 `bsps/sitl/qemu` 里的 `scons -j10`（见 [NextPilot 笔记](../../notes/How2Use-Software/nextpilot/README.md)）。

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

- **别和项目虚拟环境 `.venv` 里的 Python 混用**：Env 的脚本依赖它自带的解释器和包，混着用容易出现"pip 装了但 Env 找不到"的情况；
- `menuconfig` 在 Windows 上依赖 `curses`（用的是 Env 内置的 `windows-curses`），如果是自己配的 Python 环境跑 kconfiglib，需要 `pip install windows-curses`；
- Env 里的 GCC 版本较老，编新版芯片或需要 C++17 时，可以改成用自己装的 [Arm GNU Toolchain](#arm-gnu-toolchain)，在 `rtconfig.py` 里指定工具链前缀与路径。

---

## 装完统一检查

在仓库根目录执行：

```powershell
$py = ".venv\Scripts\python.exe"

& $py --version
git --version
cmake --version
arm-none-eabi-gcc --version
```

任何一条提示"不是内部或外部命令"，基本都是 **PATH 没配好**：改完 PATH 必须**重开终端**，PowerShell 里也可以先 `$env:Path = [Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [Environment]::GetEnvironmentVariable("Path","User")` 临时刷新。

pip 包的检查见 [pip-package/README.md](../pip-package/README.md)，KiCad 见 [software-for-windows/README.md](../software-for-windows/README.md)。

---

## USB 驱动

嵌入式开发常用的 USB 驱动，主要分两类：**调试器驱动**（ST-Link、J-Link、DAP-Link）和 **USB 转串口驱动**（CH340、CP210x、FTDI 等）。

> Windows 10/11 插上设备通常会自动通过 Windows Update 装好；设备管理器里对应设备出现黄色感叹号时再手动装。驱动请从芯片厂商官网下载，别用第三方下载站（容易捆绑）。

| 驱动 | 适用设备 | 下载页面 | 说明 |
|---|---|---|---|
| STSW-LINK009 | ST-LINK / ST-LINK/V2 / ST-LINK/V2-1 / STLINK-V3 | [ST 官网（中文）](https://www.st.com.cn/zh/development-tools/stsw-link009.html) · [英文页](https://www.st.com/en/development-tools/stsw-link009.html) | ST-LINK 的 Windows USB 驱动，装完重新插拔；设备管理器里能看到 `STLink` 设备且无感叹号 |
| CH341SER | CH340 / CH341 USB 转串口（开发板、下载器最常见） | [沁恒 WCH 官网](https://www.wch.cn/downloads/CH341SER_EXE.html) · [ZIP 版](https://www.wch.cn/downloads/CH341SER_ZIP.html) | 装完插上模块，设备管理器「端口 (COM 和 LPT)」会出现 `USB-SERIAL CH340 (COMx)`；CH343 / CH9102 等其他型号到 [WCH 驱动下载](https://www.wch.cn/downloads/category/67.html) 选对应的 SER 驱动 |
| CP210x VCP | CP2102 / CP2104 等 Silicon Labs USB 转串口 | [Silicon Labs 官方](https://www.silabs.com/developers/usb-to-uart-bridge-vcp-drivers) | 页面里选 Windows 的 VCP 驱动（下载可能要填邮箱） |
| FTDI VCP | FT232R / FT2232 等 FTDI USB 转串口 | [FTDI 官网](https://ftdichip.com/drivers/vcp-drivers/) | 按系统版本选 Windows 驱动 |
| J-Link | SEGGER J-Link / J-Trace 调试器 | [SEGGER 下载页](https://www.segger.com/downloads/jlink/) | 安装 J-Link Software and Documentation Pack，自带驱动和 J-Link Commander |
| CMSIS-DAP / DAP-Link | 常见开源 DAP-Link 调试器 | 一般免驱（HID） | Windows 10/11 插上通常直接识别；识别不到先换 USB 口和线，或重刷调试器固件 |

**验证：**

- **ST-Link**：插上后在设备管理器看到 STLink 相关设备、无黄色感叹号；Keil / STM32CubeProgrammer / OpenOCD 能识别到调试器。
- **CH340**：设备管理器「端口 (COM 和 LPT)」里出现 `USB-SERIAL CH340 (COMx)`；串口助手能打开该 COM 口收发数据。
- 识别不到时先换一根**能传数据的** USB 线或换个 USB 口（很多线只能充电），再看设备管理器有没有新设备。
