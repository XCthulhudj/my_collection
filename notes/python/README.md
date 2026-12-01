# <b id="f">Python 常用库学习笔记</b>

|类别|常用库|主要用途|
| ----- | ------------------- | ------------ |
| [数学计算](#1)  | `math`、`numpy`      | 数学运算、矩阵计算    |
| [数据处理](#2)  | `pandas`            | 表格、数据分析      |
| [绘图](#3)    | `matplotlib`        | 曲线、数据可视化     |
| [科学计算](#4)  | `scipy`             | 优化、积分、插值     |
| [机器人仿真](#5) | `mujoco`            | 机器人动力学仿真     |
| [图像处理](#6)  | `opencv-python`     | 摄像头、图像识别     |
| [深度学习](#7)  | `torch`             | 神经网络、机器学习    |
| [网络通信](#8)  | `socket`、`requests` | TCP/UDP、HTTP |
| [多线程](#9)   | `threading`         | 并发执行         |
| [文件处理](#10)  | `json`、`pathlib`    | JSON、文件路径    |
| [图形界面](#11)  | `PyQt6`、`tkinter`   | GUI 界面       |

**标准库**
> <https://docs.python.org/3/library/?utm_source=chatgpt.com><sup>(python standard library)</sup> <br>
> **第一阶段：基础与工程开发** <br>
> `os`、`sys`、`pathlib`、`json`、`argparse`、`logging`、`time`、`math` <sup>(优先掌握)</sup><br><br>
> **第二阶段：机器人控制与通信** <br>
> `socket`、`struct`、`threading`、`queue`、`datetime`、`subprocess` <sup>(重点掌握)</sup><br><br>
> **第三阶段：进阶开发** <br>
> `asyncio`、`multiprocessing`、`dataclasses`、`typing`、`abc`、`unittest` <sup>(逐步学习)</sup><br>

**以下内容更需要掌握** [日常随记<sup>***python***</sup>](#0)
> **库应按照项目需求学习，学会查库而非背库** <br>
> - 变量、数据类型、列表、字典 <br>
> - `if`、`for`、`while` <br>
> - 函数、类、对象 <br>
> - 模块和包（`import`） <br>
> - 异常处理（`try/except`） <br>
> - 文件读写 <br>
> - 面向对象编程 <br>
> - 虚拟环境和 pip <br>

---

## <a id="1">数学计算</a> <sup>[top](#f)</sup>

## <a id="2">数据处理</a> <sup>[top](#f)</sup>

## <a id="3">绘图</a> <sup>[top](#f)</sup>

## <a id="4">科学计算</a> <sup>[top](#f)</sup>

## <a id="5">机器人仿真</a> <sup>[top](#f)</sup>

<details>

<summary> 最简示例： </summary>

```python
import mujoco
import mujoco.viewer
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent

XML_PATH = BASE_DIR.parent / "xml_module" / "co2_laser_xy_gantry.xml"

m = mujoco.MjModel.from_xml_path(str(XML_PATH))

d = mujoco.MjData(m)

with mujoco.viewer.launch_passive(m,d) as viewer:
    while viewer.is_running():
        mujoco.mj_step(m,d)
        viewer.sync()

print("Simulation time:", d.time)
```

</details>

## <a id="6">图像处理</a> <sup>[top](#f)</sup>

## <a id="7">深度学习</a> <sup>[top](#f)</sup>

## <a id="8">网络通信</a> <sup>[top](#f)</sup>

## <a id="9">多线程</a> <sup>[top](#f)</sup>

## <a id="10">文件处理</a> <sup>[top](#f)</sup>

## <a id="11">图形界面</a> <sup>[top](#f)</sup>

## <a id="0">PYTHON</a> <sup>[top](#f)</sup>

<details>
<summary>集合推导式</summary>

```python
#集合推导式
have = {mat.name for mat in spec.materials}
```

</details>
