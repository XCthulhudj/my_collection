# 编程语言与工具（Programming-Language）

[← 返回笔记索引](../README.md)

## 语言

| 主题 | 入口 | 内容 |
|---|---|---|
| ARM 启动汇编 | [arm-startup/](arm-startup/README.md) | 读 `startup_stm32f427xx.s`：汇编器指示 vs CPU 指令、寄存器与调用约定、向量表、Reset_Handler、`.data/.bss` 搬运、`__libc_init_array`、常见坑与练习 |
| C / C++ | [C_Cplusplus/](C_Cplusplus/README.md) | C 语法 / 官方库（`stdlib.h` 的 `strtol` 等），C++ 语法 / 官方库（进行中） |
| HTML | [html/](html/README.md) | 常用标签速查（`span`、`p`、`h1`~`h6`、语义化标签…）与 `div` / `span` 区别 |
| MuJoCo XML | [mujoco-xml/](mujoco-xml/README.md) | MJCF 主要标签：`model` / `option`、视觉与材质、`default` 继承、`worldbody`、`actuator` 及源码示例 |
| Python | [python/](python/README.md) | 常用库索引（math、numpy、pandas、struct、mujoco、OpenCV、PyTorch、socket、requests、threading、json、pathlib、PyQt6…）、MuJoCo API、综合示例、日常随记；配图在 `picture/`；子目录 [pip 镜像源](python/pip/README.md)、[pyenv（Linux）](python/pyenv-linux/README.md) |
| YAML | [yaml/](yaml/README.md) | 语法符号速查、三种基本结构、缩进规则、`\|` / `>` 多行字符串、设备树 binding 示例、锚点引用、常见坑、与 JSON 的关系 |

## 命令行与构建工具

全部在 [CLI/](CLI/README.md)：Bash、CMD 对照表、CMake、Git、Makefile、nano、PowerShell、SCons、Tcl、Vim。
