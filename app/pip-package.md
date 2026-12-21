# Python 包安装记录（pip）

[← 返回软件安装记录](README.md)

记录用 `pip` 安装到项目虚拟环境里的 Python 包。国内镜像源（临时 `-i` 用法与永久配置）见 [pip 镜像源笔记](../notes/Programming-Language/CLI/pip/README.md)。

## 速查表

| 包 | 推荐版本 | 干什么用 | 安装方式 |
|---|---|---|---|
| [MuJoCo](#mujoco) | PyPI 最新稳定版 | 物理仿真、机器人 / 强化学习 | `pip install mujoco` |

> 版本号会变，以 PyPI 页面上的 Requires 为准。

## MuJoCo

**干什么用：** 物理仿真引擎（DeepMind 开源），常用于机器人控制、强化学习、倒立摆 / 机械臂这类仿真验证。

**选哪个版本：**

- 直接用 PyPI 的最新稳定版，包名 `mujoco`，`pip` 会自动匹配 Python 版本；
- 新版本对 Python 版本有要求（3.11+ 支持较好），装之前看 PyPI 页面上的 **Requires** 一行；
- 只跑无图形界面的仿真（训练、服务器）可以装轻量包 `mujoco-core`，不带 Studio 和 OpenGL 依赖。

**安装：**

在仓库根目录执行：

```powershell
# 没有现成环境时先建一个项目虚拟环境
python -m venv .venv

# 项目统一使用仓库根目录的 .venv
$py = ".venv\Scripts\python.exe"
& $py -m pip install mujoco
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

---

## 装完统一检查

在仓库根目录执行：

```powershell
$py = ".venv\Scripts\python.exe"

& $py --version
& $py -c "import mujoco; print(mujoco.__version__)"
```

任何一条提示"不是内部或外部命令"，基本都是 **PATH 没配好**：改完 PATH 必须**重开终端**。工具链（Python、Git、CMake、arm-none-eabi 等）的检查见 [toolchains.md](toolchains.md)，KiCad 见 [software.md](software.md)。
