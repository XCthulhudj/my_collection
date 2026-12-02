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

```python
# array: numpy提供的函数，创建数组
# linalg: numpy中用于线性代数运算的模块; norm: 计算向量的范数
seg = numpy.array([3.0, 4.0])
numpy.linalg.norm(seg)
```

---

## <a id="2">数据处理</a> <sup>[top](#f)</sup>

## <a id="3">绘图</a> <sup>[top](#f)</sup>

## <a id="4">科学计算</a> <sup>[top](#f)</sup>

## <a id="5">机器人仿真</a> <sup>[top](#f)</sup>

```text
MjSpec   改结构
   │ compile()
   ▼
MjModel  查参数、改外观
   │ MjData(m)
   ▼
MjData   读状态、跑仿真
```
```python
import mujoco

spec = mujoco.MjSpec.from_file("x.xml")   # 也可以 from_string(...)
spec.body("x_carriage").add_geom()        # 按名字取 body，往上挂东西
m = spec.compile()
d = mujoco.MjData(m)
```

[`MjSpec`](#51) [`MjModel`](#52) [`MjData`](#53)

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

### <a id="51">MjSpec</a>

`spec.worldbody`、`spec.body(name)` 返回的都是可编辑对象（`MjsBody`、`MjsGeom`…）。

| 调用 | 说明 |
|---|---|
| `spec.add_material()` | 新建材质，之后 `geom.material = "名字"` |
| `body.add_geom()` / `.add_site()` / `.add_light()` / `.add_camera()` | 往 body 上挂几何 / 站点 / 灯 / 相机 |
| `spec.geom("名字")` / `spec.body("名字")` / `spec.site("名字")` | 按名字取可编辑对象（等价于查 id 但能直接改） |
| `spec.compile()` / `spec.to_xml()` | 编译成 MjModel / 导出 XML 字符串 |
| `spec.copy()` | 深拷贝一份再改，做 A/B 变体很省事 |

坑：

- `geom.size`、`geom.pos` 都是**3 元组**，圆柱只填两个也要写 `[r, hh, 0.0]`，否则报 `incompatible function arguments`；
- `spec.geom("x").id` 在 **compile 之前是 -1**，compile 之后才有真实 id（实测：编译前 -1，编译后 1）；
- `light` 的 `target` 只能填 **已存在的 body 名字**，填坐标或写错会直接 `ValueError: unknown target body in light`；
- 新版 MjSpec 的灯没有 `directional` 字段，用 `type`（`mujoco.mjtLightType.mjLIGHT_SPOT` 等）。

### <a id="52">MjModel</a>

大部分字段是 numpy 视图。**参数类**（颜色、尺寸、阻尼）可以直接改；**结构类**（增删 body/geom、改关节类型）必须重新 compile。

| 字段 | 形状 | 用途 |
|---|---|---|
| `m.opt.timestep` / `m.opt.gravity` / `m.opt.integrator` | 标量 | 步长、重力、积分器 |
| `m.nq` / `m.nv` / `m.nu` / `m.ngeom` / `m.nsite` / `m.nlight` / `m.nkey` | 标量 | 数量自检（确认只有几个自由度、有没有多余关节） |
| `m.geom_pos` / `m.geom_quat` / `m.geom_size` | (ngeom,3/4/3) | 改几何位置、姿态、尺寸 |
| `m.geom_rbound` / `m.geom_bodyid` | (ngeom,) | 包围球半径 / 属于哪个 body |
| `m.mat_rgba` / `m.mat_emission` | (nmat,4) / (nmat,) | 颜色透明度、自发光（激光束亮灭就是它） |
| `m.site_rgba` / `m.light_active` / `m.light_pos` | (nsite,4) / (nlight,) / (nlight,3) | 站点颜色、灯开关、灯位置 |
| `m.body_mass` / `m.body_inertia` / `m.dof_damping` | (nbody,) / (nbody,3) / (nv,) | 质量核对、阻尼（跟随误差的来源） |
| `m.jnt_range` / `m.actuator_ctrlrange` | (njnt,2) / (nu,2) | 关节行程、执行器量程（Control 面板滑块范围） |
| `m.key_qpos` / `m.key_ctrl` | (nkey,nq) / (nkey,nu) | 预设位姿 |

按名字查 id：

```python
gid = mujoco.mj_name2id(m, mujoco.mjtObj.mjOBJ_GEOM, "board")
mid = mujoco.mj_name2id(m, mujoco.mjtObj.mjOBJ_MATERIAL, "laser_red")
name = mujoco.mj_id2name(m, mujoco.mjtObj.mjOBJ_BODY, 5)
```

4.x 还有便捷访问器（实测存在）：`m.geom("board").id`、`m.body("x_carriage")`、`m.site(...)`、`m.material(...)`、`m.light(...)`、`m.camera(...)`

> 性能提示：循环里反复 `mj_name2id` 会慢，正确姿势是**启动时查一次存成整数**，之后全用下标访问。

### <a id="53">MjData</a>

| 字段 | 说明 |
|---|---|
| `d.qpos` / `d.qvel` / `d.qacc` | 广义位置 / 速度 / 加速度（两个 slide 关节就是 2 个数） |
| `d.ctrl` | 执行器输入；`position` 执行器时**就是目标位置**，超出 `ctrlrange` 会被夹住 |
| `d.xpos` / `d.xquat` / `d.xmat` | 各 body 世界系位置 / 姿态（每步后有效） |
| `d.site_xpos` / `d.site_xmat` | 站点世界坐标——算焦点、算落点用它 |
| `d.geom_xpos` / `d.geom_xmat` | 各 geom 世界位置（改 `m.geom_pos` 后要 `mj_forward` 才同步） |
| `d.sensordata` | 传感器读数（配合 `m.sensor_adr` 取段） |
| `d.ncon` / `d.contact` | 接触点个数与数组（力、穿透深度） |
| `d.time` | 仿真时间 |

```python
mujoco.mj_forward(m, d)     # 只算派生量（xpos/site_xpos/接触），不积分、不推进时间
mujoco.mj_step(m, d)        # 一步完整仿真：力→加速度→积分→time += dt
mujoco.mj_step(m, d, n)     # 连走 n 步（自己写循环时开销更小）
mujoco.mj_resetData(m, d)   # 状态清零（R 键回零 = 它 + mj_forward）
mujoco.mj_resetDataKeyframe(m, d, k)   # 载入第 k 个 keyframe
```

要在自己的控制循环里读接触力、改力，分两步：`mj_step1`（算到加速度）→ 读/改 → `mj_step2`（积分）。普通回放用不到。

```python
mujoco.mj_kinematics(m, d)                      # 只算位置（比 forward 便宜）
mujoco.mj_jacSite(m, d, jacp, jacr, site_id)    # 站点雅可比：关节速度→笛卡尔速度
mujoco.mj_inverse(m, d)                         # 逆动力学（给 qacc 求 qfrc）
mujoco.mj_energyPos(m, d)                       # 势能
```

### mujoco.viewer API <sup>(扩展)</sup>

```python
import mujoco
import mujoco.viewer
from pathlib import Path
import time
import numpy as np

from co2_gantry_package.crc32c import crc32c
from co2_gantry_package.model import build, BOARD_CENTER
from co2_gantry_package.marker import Marker
from co2_gantry_package.control import command

# import sys
# print(Path(__file__).resolve().parent)
# print(__package__)
# print("模块搜索路径：")
# for path in sys.path:
#     print(path)

BASE_DIR = Path(__file__).resolve().parents[2]

XML_PATH = BASE_DIR / "xml_module" / "co2_laser_xy_gantry.xml"

def main():
    m = build()
    d = mujoco.MjData(m)
    marker = Marker(m,d)
    state = {"auto":True}

    def on_key(key):
        if key == 32:
            marker.toggle()

    with mujoco.viewer.launch_passive(m, d, key_callback=on_key) as viewer:
        viewer.cam.lookat[:] = (BOARD_CENTER[0], BOARD_CENTER[0], 0.0)
        viewer.cam.distance, viewer.cam.azimuth, viewer.cam.elevation = 1.75, 128, -34
        wall0 = time.perf_counter()
        last_cmd = d.ctrl.copy()
        while viewer.is_running():
            target = time.perf_counter()-wall0
            steps = 0
            while d.time < target and steps < 40:
                if state["auto"]:
                    if np.abs(d.ctrl - last_cmd).max() > 1e-6:
                        state["auto"] = False
                    else:
                        command(d, d.time)
                        last_cmd = d.ctrl.copy()
                mujoco.mj_step(m,d)
                marker.update()
                steps += 1
            viewer.sync()

    print("Simulation time:", d.time)

if __name__ == "__main__":
    main()

```

| 成员 | 说明 |
|---|---|
| `v.cam` | 自由相机：`lookat / distance / azimuth / elevation / type` |
| `v.opt` | `MjvOption`：`v.opt.flags[mujoco.mjtVisFlag.mjVIS_JOINT] = False` 关关节显示 |
| `v.lock()` | 上下文管理器，改 model/data 时持锁（不持锁会偶发 `stack is in use` 竞态） |
| `v.sync()` | 每帧刷一次，内部自己加锁 |
| `v.set_texts((font, gridpos, text1, text2))` | HUD 两行文字；**字体没有中文**，中文显示成方块 |
| `v.set_figures(...)` / `v.clear_figures()` | 右上角曲线图 |
| `v.user_scn` | 往场景塞装饰 geom（`mjv_initGeom` + `mjv_connector`），不动 MjModel |
| `v.perturb` | 鼠标扰动的参数 |
| `v.update_mesh/hfield/texture` | 运行中换资源 |
| `v.is_running()` / `v.close()` | 生命周期 |

---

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
# 遍历spec.materials中所有元素，取出每个元素的name属性，组成集合赋值给have
have = {mat.name for mat in spec.materials}
```

</details>

<details>
<summary>三元表达式</summary>

```python
# 变量 = 值1 if 条件 else 值2
var = VALUE1 if True else VALUE2
```

</details>

<details>
<summary>setdefault(key, [])</summary>

```python
# setdefault(key, [])：
# 如果字典中已经存在key，就返回它对应的值
# 如果不存在，则创建这个键，并将其值设置为空列表[]
self.grid.setdefault((int(p[0] // self.cell), int(p[1] // self.cell)), []).append(float(p[0]), float(p[1]))
```

</details>

<details>
<summary>列表推导式（带条件过滤）</summary>

```python
# [表达式 for 变量 in 可迭代对象 if 条件]
nums = [1, 2, 3, 4, 5]

squares = [n * n for n in nums]            # [1, 4, 9, 16, 25]
evens = [n for n in nums if n % 2 == 0]    # [2, 4]
labels = [f"s{i}" for i in range(3)]       # ['s0', 's1', 's2']
```

</details>

<details>
<summary>字典推导式</summary>

```python
# {键: 值 for 变量 in 可迭代对象}
pairs = {"a": 1, "b": 2}

flipped = {v: k for k, v in pairs.items()}          # {1: 'a', 2: 'b'}
big = {k: v for k, v in pairs.items() if v > 1}     # {'b': 2}
```

</details>

<details>
<summary>生成器表达式与 yield</summary>

```python
# 生成器不一次性占内存，适合大数据量、逐点处理
total = sum(n * n for n in range(1000))    # 括号里就是生成器表达式

def count_up(n):
    i = 0
    while i < n:
        yield i        # 每次 next() 走到这里返回，函数状态自动保留
        i += 1

print(list(count_up(3)))     # [0, 1, 2]
```

</details>

<details>
<summary>切片技巧</summary>

```python
a = [0, 1, 2, 3, 4, 5]

a[1:4]      # [1, 2, 3]
a[:3]       # [0, 1, 2]
a[-2:]      # [4, 5]
a[::-1]     # [5, 4, 3, 2, 1, 0]，反转
a[::2]      # [0, 2, 4]，步长 2
a[:]        # 浅拷贝一份（只复制最外层）
```

</details>

<details>
<summary>enumerate 与 zip</summary>

```python
names = ["imu", "gps", "mag"]

# 同时拿下标和元素，不用自己维护计数器
for i, name in enumerate(names):
    print(i, name)                  # 0 imu / 1 gps / 2 mag

# 同时遍历多个列表，长度不同时以最短的为准
vals = [1.0, 2.0, 3.0]
for name, v in zip(names, vals):
    print(f"{name}={v}")
```

</details>

<details>
<summary>sorted 与 key（多级排序）</summary>

```python
rows = [("imu", 3, 0.9), ("gps", 1, 0.5), ("mag", 2, 0.7)]

by_prio = sorted(rows, key=lambda r: r[1])          # 按第 2 列升序
both = sorted(rows, key=lambda r: (r[1], -r[2]))    # 先第 2 列升序，再第 3 列降序

names = [r[0] for r in rows]                        # 取某一列
```

</details>

<details>
<summary>any 与 all</summary>

```python
flags = [True, False, True]
print(any(flags))    # True：任意一个为真
print(all(flags))    # False：全为真才 True

vals = [0.1, 0.2, -1.0]
print(any(v < 0 for v in vals))     # True，检查是否存在非法值
```

</details>

<details>
<summary>字符串常用操作</summary>

```python
s = "  imu, gps,  mag  "

s.strip()                  # 'imu, gps,  mag'，去两端空白
s.split(",")               # ['  imu', ' gps', '  mag']，按分隔符切
",".join(["a", "b"])       # 'a,b'，列表拼字符串
"abc".replace("b", "x")    # 'axc'
"imu_0".startswith("imu")  # True
"imu_0".endswith("0")      # True
```

</details>

<details>
<summary>f-string 格式化</summary>

```python
x = 3.14159

print(f"{x:.2f}")        # 3.14，保留两位小数
print(f"{x:8.2f}")       # '    3.14'，宽度 8 右对齐
print(f"{1234567:,}")    # 1,234,567，千分位
print(f"{0.25:.0%}")     # 25%，百分比

name, v = "imu", 0.5
print(f"{name:>6} = {v:<6.3f}")   # '   imu = 0.500 '
```

</details>

<details>
<summary>可变默认参数陷阱</summary>

```python
# 坑：默认值只在函数定义时创建一次，会被所有调用共享
def bad(item, box=[]):
    box.append(item)
    return box

print(bad(1))    # [1]
print(bad(2))    # [1, 2]   ← 上一次的结果还在

# 正确：默认用 None，函数内部再创建
def good(item, box=None):
    if box is None:
        box = []
    box.append(item)
    return box
```

</details>

<details>
<summary>*args 与 **kwargs</summary>

```python
# *args：任意个位置参数，打包成元组
def total(*args):
    return sum(args)

total(1, 2, 3)      # 6

# **kwargs：任意个关键字参数，打包成字典
def show(**kwargs):
    for k, v in kwargs.items():
        print(k, v)

show(speed=100, angle=30)
```

</details>

<details>
<summary>元组解包与交换</summary>

```python
a, b = 1, 2
a, b = b, a            # 交换，不需要临时变量

point = (3, 4)
x, y = point           # 解包

first, *rest = [1, 2, 3, 4]    # first=1, rest=[2, 3, 4]

# 函数返回多个值，本质是返回元组
def minmax(data):
    return min(data), max(data)

lo, hi = minmax([3, 1, 5])
```

</details>

<details>
<summary>字典 get 与合并</summary>

```python
cfg = {"speed": 100}

print(cfg.get("speed"))        # 100
print(cfg.get("angle", 0))     # 0，键不存在时给默认值，不会 KeyError

for k, v in cfg.items():       # 遍历键值对
    print(k, v)

# 合并两个字典（Python 3.9+）
base = {"a": 1}
extra = {"b": 2}
merged = base | extra          # {'a': 1, 'b': 2}
```

</details>

<details>
<summary>集合运算</summary>

```python
a = {1, 2, 3}
b = {3, 4}

a | b     # {1, 2, 3, 4}，并集
a & b     # {3}，交集
a - b     # {1, 2}，差集
a ^ b     # {1, 2, 4}，对称差

set([1, 2, 2, 3])      # {1, 2, 3}，去重（顺序不保证）
```

</details>

<details>
<summary>类型注解与 dataclass</summary>

```python
from dataclasses import dataclass

# 注解只是提示，运行时不强制检查
def add(a: int, b: int) -> int:
    return a + b

# dataclass 自动生成 __init__ / __repr__，适合放配置和状态
@dataclass
class Config:
    speed: float = 100.0
    name: str = "imu"

c = Config(speed=50.0)
print(c)      # Config(speed=50.0, name='imu')
```

</details>

<details>
<summary>if __name__ == "__main__"</summary>

```python
# 直接运行本文件时 __name__ 是 "__main__"；被 import 时是模块名
def main():
    print("程序入口")

if __name__ == "__main__":
    main()
```

用途：同一个文件既能当脚本运行，也能被别的模块 import 而不触发自动执行。

</details>

<details>
<summary>计时（perf_counter）</summary>

```python
import time

t0 = time.perf_counter()
for _ in range(100000):
    pass
cost = time.perf_counter() - t0

print(f"耗时 {cost:.3f} s")     # perf_counter 精度高于 time.time()
```

</details>

<details>
<summary>随机数</summary>

```python
import random

random.random()                 # [0, 1) 的浮点数
random.uniform(-1, 1)           # 指定区间的浮点数
random.randint(1, 6)            # 指定区间的整数（含两端）
random.choice(["a", "b"])       # 随机取一个元素

items = [1, 2, 3]
random.shuffle(items)           # 原地打乱列表

random.seed(42)                 # 固定种子，结果可复现
```

</details>

<details>
<summary>argparse 命令行参数</summary>

```python
import argparse

parser = argparse.ArgumentParser(description="演示")
parser.add_argument("--steps", type=int, default=1000, help="仿真步数")
parser.add_argument("--headless", action="store_true", help="无界面模式")
args = parser.parse_args()

print(args.steps, args.headless)

# 用法：python demo.py --steps 500 --headless
```

</details>

<details>
<summary>subprocess 调用外部命令</summary>

```python
import subprocess

# 拿输出（cmake、scons 这类命令在 Windows 上要走 shell 或写成列表）
r = subprocess.run(["cmake", "--version"], capture_output=True, text=True)
print(r.returncode, r.stdout)

# 命令是字符串、需要 shell 解析时用；check=True 失败直接抛异常
subprocess.run("scons -j8", shell=True, check=True)
```

</details>

<details>
<summary>assert 与调试打印（!r）</summary>

```python
# 断言：条件不成立抛 AssertionError，适合自检假设
x = 3
assert x > 0, f"x 应该为正，实际是 {x}"

# !r 用 repr 显示，能看清类型和边界（字符串带引号，None 显示 None）
value = "100"
print(f"value={value!r} type={type(value).__name__}")
```

</details>