# 代码示例（code）

可运行的最小示例，配合 `notes/` 里的笔记使用。每个示例目录自带源码与 `README.md`。

| 目录 | 内容 | 对应笔记 |
|---|---|---|
| [cmake_demo/](cmake_demo/) | CMake 示例：C 源码编库（`src/usr_math.c`）+ C++ `main.cpp` 链接，`run.ps1` 一键跑 | [CMake 笔记](../notes/Programming-Language/CLI/cmake/README.md) |
| [html_demo/](html_demo/) | HTML 示例：`site/index.html` 基础标签、`site1/` 我的第一个网站、`site2/` 今日小清单（HTML+CSS+JS 待办清单）、`launch.cmd` 本地服务器启动脚本（详见 [html_demo/README.md](html_demo/README.md)） | [HTML 笔记](../notes/Programming-Language/html/README.md) |
| [makefile_demo/](makefile_demo/) | Windows + `mingw32-make` 示例：多源文件 + 头文件通配（`Makefile`、`main.c`、`src/usr_math.c`） | [Makefile 笔记](../notes/Programming-Language/CLI/makefile/README.md) |
| [scons_demo/](scons_demo/) | SCons 示例：`SConstruct` + `SConscript`（C 源码编库 + C++ `main.cpp`） | [SCons 笔记](../notes/Programming-Language/CLI/scons/README.md) |
| [python_demo/](python_demo/) | Python 包结构示例：`package/`（`usr_math.py` 四则运算、`usr_tcp.py` TCP 回显）+ `main.py` 入口 | [Python 笔记](../notes/Programming-Language/python/README.md) |
| [vscode_c_demo/](vscode_c_demo/) | VS Code 调试配置示例（`.vscode/launch.json`、`tasks.json` + `main.c`），注意配置文件需放在工作区根目录 | [VS Code 笔记](../notes/Recommended-Configurations/vscode-extension/README.md) |
| [simulation/](simulation/) | 两个仿真子目录（见 [simulation/README.md](simulation/README.md)）：`matlab/`（机械臂 MDH 正逆运动学、雅可比、旋转误差、MLP 拟合示例）和 `mujoco/`（2D 龙门激光仿真：`co2_gantry_package/`、`examples/`、`xml_module/`） | [MuJoCo XML 笔记](../notes/Programming-Language/mujoco-xml/README.md)、[轨迹规划 sim](../notes/Theory-Study/Control-Theory/sim/README.md) |

## 约定

- 构建产物不进库：根目录 `.gitignore` 已忽略 `build/`、`bin/`。
- 新增示例放 `code/<主题>_demo/`，自带源码 + 简短 `README.md`，并在上表登记一行。
