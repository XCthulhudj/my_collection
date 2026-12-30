# <b id="f">Python 常用库学习笔记<sub>[(推荐教程)](https://www.runoob.com/python3/python3-basic-syntax.html)</sub></b>

> 子目录：[pip 镜像源](pip/README.md) · [pyenv（Linux 多环境管理）](pyenv-linux/README.md)

| 类别 | 常用库 | 主要用途 |
| :---: | :---: | :---: |
| [数学计算](#1)  | `math`、`numpy`      | 数学运算、矩阵计算 |
| [数据处理](#2)  | `struct`、`pandas`、`queue`   | 数据分析、表格、队列 |
| [绘图](#3)    | `matplotlib`        | 曲线、数据可视化 |
| [科学计算](#4)  | `scipy`             | 优化、积分、插值 |
| [机器人仿真](#5) | `mujoco`            | 机器人动力学仿真 |
| [图像处理](#6)  | `opencv-python`     | 摄像头、图像识别 |
| [深度学习](#7)  | `torch`             | 神经网络、机器学习 |
| [网络通信](#8)  | `socket`、`requests` | TCP/UDP、HTTP |
| [多线程](#9)   | `threading`         | 并发、并行 |
| [文件处理](#10)  | `json`、`pathlib`    | JSON、文件路径 |
| [图形界面](#11)  | `PyQt6`、`tkinter`   | GUI 界面 |
| [调试](#12) | `logging、sys` | 日志、环境交互 |

**标准库**
> <sup>[ Official Standard Library Documentation](https://docs.python.org/3/library/?utm_source=chatgpt.com)</sup> <br>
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

## <div align="center"><a id="1">数学计算</a> <sup>[top](#f)</sup></div>

```python
# array: numpy提供的函数，创建数组
# linalg: numpy中用于线性代数运算的模块; norm: 计算向量的范数
seg = numpy.array([3.0, 4.0])
numpy.linalg.norm(seg)
```

---

## <div align="center"><a id="2">数据处理</a> <sup>[top](#f)</sup></div>

| [struct](#21) | [pandas](#22) | [queue](#23) |
| --- | --- | --- |

### 1. <a id="21">struct</a>

<details>
<summary>简单示例</summary>

> 把整数1000转换成4字节二进制数据 <br>
> 输出： <br>
> ```
> b'\x00\x00\x03\xe8'
> <class 'bytes'>
> ```

```python
import struct

data = struct.pack(">I", 1000)

print(data)
print(type(data))
```

<br>

> 反向解析 <sub>`unpack()返回的是元组`</sub> <br>

```python
result = struct.unpack(">I", data)
print(result)  # (1000,)
```

</details>

<details>
<summary>格式符</summary>

| 格式符 | 含义         | 字节数 |
| --- | --- | --- |
| `B` | 无符号 8 位整数  | 1   |
| `b` | 有符号 8 位整数  | 1   |
| `H` | 无符号 16 位整数 | 2   |
| `h` | 有符号 16 位整数 | 2   |
| `I` | 无符号 32 位整数 | 4   |
| `i` | 有符号 32 位整数 | 4   |
| `f` | 32 位浮点数    | 4   |
| `d` | 64 位浮点数    | 8   |

</details>

<details>
<summary>字节序</summary>

| 符号  | 含义                 |
| --- | --- |
| `>` | 大端序（Big-Endian）    |
| `<` | 小端序（Little-Endian） |
| `!` | 网络字节序（大端序）         |

</details>

<details>
<summary>处理多数据</summary>

    ┌────┬──────────────┬───────────────────────┬───────────────────────┐
    │帧头│  数据长度     │      设备编号          │      浮点数据          │
    │1 B │    2 B       │        4 B            │        4 B            │
    └────┴──────────────┴───────────────────────┴───────────────────────┘
     └──────────────── 11 字节 ─────────────────────────────────────────┘
```python
# 打包
struct.pack(">BHIf", 0xAA, 100, 12345, 25.5)

# 解析
header, length, device_id, temperature = struct.unpack(">BHIf", frame)
```

</details>

### 2. <a id="22">pandas</a>



### 3. <a id="23">queue</a>



---

## <div align="center"><a id="3">绘图</a> <sup>[top](#f)</sup></div>

---

## <div align="center"><a id="4">科学计算</a> <sup>[top](#f)</sup></div>

---

## <div align="center"><a id="5">机器人仿真</a> <sup>[top](#f)</sup></div>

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

| [`MjSpec`](#51) | [`MjModel`](#52) | [`MjData`](#53) |
| --- | --- | --- |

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

### <div align="center"><a id="51">MjSpec</a></div>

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

### <div align="center"><a id="52">MjModel</a></div>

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

### <div align="center"><a id="53">MjData</a></div>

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

#### 获取关节位置

```python
def joint_pos(m, d, name):
    jid = mujoco.mj_name2id(m, mujoco.mjtObj.mjOBJ_JOINT, name)
    return d.qpos[m.jnt_qposadr[jid]]
```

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

### <div align="center">mujoco.viewer API <sup>(扩展)</sup></div>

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

## <div align="center"><a id="6">图像处理</a> <sup>[top](#f)</sup></div>

---

## <div align="center"><a id="7">深度学习</a> <sup>[top](#f)</sup></div>

---

## <div align="center"><a id="8">网络通信</a> <sup>[top](#f)</sup></div>

| [socket](#81) | [requests](#82) |
| --- | --- |

### 1. <a id="81">socket</a>

<div align="center">
    <img src="./picture/套接字工作流程.png" width="100%">
</div>

> 1. 服务器端先初始化Socket，建立一个套接字 <br>
> 1. 与端口绑定(bind)，用 bind 函数来绑定一个端口号和 IP 地址。 <br>
> 1. 对端口进行监听(listen)，服务器调用 listen 函数，使服务器的这个端口和 IP 处于监听状态 <br>
> 1. 服务器调用accept`阻塞`，等待客户端连接。等待客户机的连接。 <br>
> 1. 客户机用 socket 函数建立一个套接字,设定远程 IP 和端口。 <br>
> 1. 客户机调用 connect 函数连接远程计算机指定的端口。 <br>
> 1. 服务器用 accept 函数来接受远程计算机的连接,建立起与客户机之间的通信。 <br>
> 1. 建立连接以后，客户机用 write 函数向 socket 中写入数据。也可以用 read 函数读取服务器发送来的数据。 <br>
> 1. 服务器用 read 函数读取客户机发送来的数据,也可以用 write 函数来发送数据。 <br>
> 1. 完成通信以后,用 close 函数关闭 socket 连接。 <br>

<div align="center">
	<img src="./picture/socket.png" width="100%">
</div>


<details>
<summary> socket模块常量 </summary>

| 名称                    | 类型  | 作用                |
| --- | --- | --- |
| `socket.AF_INET`      | 常量  | 使用 IPv4 地址族       |
| `socket.SOCK_STREAM`  | 常量  | 使用 TCP 流式套接字      |
| `socket.SOL_SOCKET`   | 常量  | 表示套接字层级的选项        |
| `socket.SO_REUSEADDR` | 常量  | 允许地址重用，常用于服务器快速重启 |
| `socket.timeout`      | 异常类 | 套接字操作超时异常         |
| `socket.AF_INET6`     | 常量  | 使用 IPv6 地址族       |
| `socket.SOCK_DGRAM`   | 常量  | 使用 UDP 数据报套接字     |

</details>

<details>
<summary>创建与配置套接字</summary>

| 方法                           | 参数                      | 作用                | 代码示例                                                         |
| ---------------------------- | ----------------------- | ----------------- | ------------------------------------------------------------ |
| `socket.socket()`            | `family, type`          | 创建套接字对象           | `socket.socket(socket.AF_INET, socket.SOCK_STREAM)`          |
| `socket.create_connection()` | `address, timeout`      | 创建 TCP 连接并返回套接字对象 | `socket.create_connection(("127.0.0.1", 4241), timeout=5)`   |
| `setsockopt()`               | `level, optname, value` | 设置套接字选项           | `sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)` |
| `settimeout()`               | `value`                 | 设置套接字操作超时时间，单位秒   | `sock.settimeout(2)`                                         |
| `gettimeout()`               | 无                       | 获取当前超时时间          | `sock.gettimeout()`                                          |
| `getsockopt()`               | `level, optname`        | 获取套接字选项           | `sock.getsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR)`    |

</details>

<details>
<summary>TCP 服务器端方法</summary>

| 方法         | 参数        | 作用                  | 代码示例                                         |
| ---------- | --------- | ------------------- | -------------------------------------------- |
| `bind()`   | `address` | 将套接字绑定到指定 IP 和端口    | `sock.bind(("127.0.0.1", 4241))`             |
| `listen()` | `backlog` | 开始监听客户端连接           | `sock.listen(128)`                           |
| `accept()` | 无         | 等待客户端连接，返回客户端套接字和地址 | `client_socket, client_addr = sock.accept()` |

</details>

<details>
<summary>TCP 客户端方法</summary>

| 方法                           | 参数                 | 作用          | 代码示例                                           |
| ---------------------------- | ------------------ | ----------- | ---------------------------------------------- |
| `connect()`                  | `address`          | 主动连接服务器     | `sock.connect(("127.0.0.1", 4241))`            |
| `socket.create_connection()` | `address, timeout` | 创建套接字并连接服务器 | `socket.create_connection(address, timeout=5)` |

</details>

<details>
<summary>TCP数据收发方法</summary>

| 方法          | 参数        | 返回值     | 作用                 |
| ----------- | --------- | ------- | ------------------ |
| `send()`    | `data`    | 发送的字节数  | 发送数据，但不保证一次发送完毕    |
| `sendall()` | `data`    | `None`  | 持续发送，直到数据全部发送或发生错误 |
| `recv()`    | `bufsize` | `bytes` | 接收数据，最多接收指定字节数     |
| `close()`   | 无         | `None`  | 关闭套接字              |

</details>

<details>
<summary>异常类型</summary>

| 异常                     | 作用          |
| ---------------------- | ----------- |
| `socket.timeout`       | 套接字操作超时     |
| `ConnectionError`      | 连接相关错误的基类   |
| `ConnectionResetError` | 对端强制重置连接    |
| `OSError`              | 操作系统层面的错误基类 |

</details>

<details>
<summary>扩展方法</summary>

| 方法                  | 作用             |
| ------------------- | -------------- |
| `shutdown(how)`     | 禁止套接字的接收、发送或两者 |
| `getsockname()`     | 获取本地套接字地址      |
| `getpeername()`     | 获取远端套接字地址      |
| `fileno()`          | 获取套接字对应的文件描述符  |
| `getblocking()`     | 获取是否处于阻塞模式     |
| `setblocking(flag)` | 设置阻塞或非阻塞模式     |
| `makefile()`        | 创建与套接字关联的文件对象  |

</details>

<details>
<summary>TCP客户端-发送数据示例</summary>

```python
from socket import *
 
# 创建socket
tcp_client_socket = socket(AF_INET, SOCK_STREAM)
 
# 目的信息
server_ip = input("请输入服务器ip:")
server_port = int(input("请输入服务器port:"))

# 链接服务器(会阻塞等待，可以设置超时时间socket.settimeout())
tcp_client_socket.connect((server_ip, server_port))
 
# 提示用户输入数据
send_data = input("请输入要发送的数据：")
 
# send()方法不一定能全部发送
tcp_client_socket.send(send_data.encode("gbk"))
 
# 关闭套接字
tcp_client_socket.close()
```

</details>

<details>
<summary>TCP服务器端-接收数据示例</summary>

```python
import socket

#创建socket
tcp_server_socket = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
tcp_server_socket.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)

#本地IP 端口
address = ("127.0.0.1", 4241)

#绑定
tcp_server_socket.bind(address)

#使用socket创建的套接字默认的属性是主动的，使用listen将其变为被动的，这样就可以接收别人的链接了
tcp_server_socket.listen(128)

# 如果有新的客户端来链接服务器，那么就产生一个新的套接字专门为这个客户端服务
# client_socket用来为这个客户端服务
# tcp_server_socket就可以省下来专门等待其他新客户端的链接
client_socket, client_addr = tcp_server_socket.accept()

# 接收对方发送过来的数据
recv_data = client_socket.recv(1024) # 接收1024个字节
print('接收到的数据为：', recv_data.decode('gbk'))

# 关闭为这个客户端服务的套接字，只要关闭了，就意味着为不能再为这个客户端服务了，如果还需要服务，只能再次重新连接
client_socket.close()
```

</details>

<details>
<summary>综合示例</summary>

```txt
D:\Data\FPGA\co2_laser\sim\mujoco\src
├─ start_simulation.bat      
├─ co2_gantry_package\
│  ├─ __init__.py            
│  ├─ tcp_4241.py            
│  ├─ control.py             
│  ├─ model.py               
│  ├─ marker.py              
│  ├─ crc32c.py              
│  └─ __pycache__\              
└─ examples\
   ├─ co2_gantry.py          
   ├─ demo.py                
   └─ __pycache__\                        
```

```python
#tcp_4241.py

import socket
import logging

logging.basicConfig(level=logging.INFO,
                    format="%(asctime)s [%(levelname)s] %(message)s",
                    datefmt="%Y-%m-%d %H:%M:%S",
                    encoding="utf-8")

class TcpServer:
    def __init__(self):
        self.logger = logging.getLogger(__name__)
        self.address = ("127.0.0.1",4241)
        self.socket = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        self.client_socket = None
        self.client_addr = None

    def creat(self):
        self.logger.info("Created the socket")
        self.socket.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        self.logger.info("Bound the IP: 127.0.0.1:4241")
        self.socket.bind(self.address)
        self.socket.settimeout(1)

    def listening(self):
        if self.client_addr == None or self.client_socket == None:
            try:
                self.logger.info("Waiting for client...")
                self.socket.listen(128)
                self.client_socket, self.client_addr = self.socket.accept()
            except socket.timeout: return
        else: return

    def close(self):
        if self.client_addr == None or self.client_socket == None:
            return
        else:
            self.logger.info("Connection was closed")
            self.client_socket.close()
            self.client_addr, self.client_socket = None, None

    def connecting(self):
        if self.client_addr == None or self.client_socket == None:
            return
        try:
            data = self.client_socket.recv(1024)
            if data:
                for line in data.split(b"\r\n"):
                    if not line: continue
                    self.logger.info("%r", line)

                    line = line.strip()
                    command = line.decode("utf-8", "ignore")
                    if command.upper().startswith("GET_PARAM"):
                        name = command[len("GET_PARAM"):].strip()
                        reply = f"PARAM_GET_OK: {name}=10000\r\n"
                    elif command.upper().startswith("OBTAIN_VERSION"):
                        reply = "Version number is: SIM-CO2-1.0.0\r\n"
                    else:
                        reply = "ERROR: UNKNOWN_COMMAND\r\n"
                    self.logger.info("%s -> %s", command, reply.strip())
                    self.client_socket.sendall(reply.encode())
            else:
                self.close()
        except socket.timeout:
            return
        except ConnectionResetError as e:
            self.logger.warning("Connection Reset: %s", e)
            self.close()
        except OSError as e:
            self.logger.error("Socket error: %s", e)
            self.close()


class TcpClient:
    def __init__(self):
        self.logger = logging.getLogger(__name__)
        self.address = ("127.0.0.1",4241)
		# IPv4地址族，TCP协议
        self.socket = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        self.is_connected = False

    def connecting(self):
        if self.is_connected == False:
            self.logger.info("Waiting for connection: 127.0.0.1:4241")
            try:
                # self.socket.connect(self.address)
                # socket.create_connection()省去了 self.socket = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
                self.socket = socket.create_connection(self.address, timeout=5)
                self.socket.settimeout(2)
                self.is_connected = True
                self.logger.info("Connected successfully")
            except (socket.timeout, ConnectionError, OSError) as e:
                self.logger.error("Connection failed: timeout=5s")
        else:
            self.socket.sendall(b"hello\r\n")
            try:
                data = self.socket.recv(1024)
                if data:
                    for line in data.split(b"\r\n"):
                        if line:
                            self.logger.info("%r", line)
            except socket.timeout: return
            

```

```python
#demo.py

import logging
import time
from co2_gantry_package import tcp_4241

logging.basicConfig(level=logging.INFO,
                    encoding="utf-8")

def main():
    tcp_server = tcp_4241.TcpServer()
    tcp_server.creat()
    while True:
        tcp_server.listening()
        tcp_server.connecting()
        time.sleep(0.1)

# def main():
#     tcp_client = tcp_4241.TcpClient()
#     while True:
#         tcp_client.connecting()
#         time.sleep(0.1)

if __name__ == "__main__":
    try: main()
    except KeyboardInterrupt:
        logging.info("exit")
```

</details>

<sub>[原文链接](https://blog.csdn.net/qq_19446965/article/details/105183552 "csdn")</sub>

### 2. <a id="82">requests</a>

---

## <div align="center"><a id="9">多线程</a> <sup>[top](#f)</sup></div>

1. #### 基础

> - 主线程会等待所有线程执行结束再结束 <br>
> - 线程无序 <br>
> - 守护主线程（主线程退出，子线程销毁不再执行）： <br>
>> 1. `threading.Thread(target=子线程函数名, daemon=True)` <br>
>> 2. `线程对象.setDaemon(True)`
<details>
<summary>该示例保证在触发ctrl+c时，所有线程能够退出</summary>

```python
import threading

stop_event = threading.Event()

def server():
	while not stop_event.is_set():
		print("server is alive")

def simulator():
	while not stop_event.is_set():
		print("simulator is alive")

if __name__ == "__main__"
	server_thread = threading.Thread(target=server, daemon=True)
	simulator_thread = threading.Thread(target=simulator, daemon=True)
	server_thread.start()
	simulator_thread.start()
	
	try:
		while True:
			print("Main thread is alive")
	except KeyboardInterrupt:
		stop_event.set()
```

</details>

2. #### 多线程共享全局变量(互斥锁（避免死锁）)

<details>
<summary>简单示例（未加互斥锁）</summary>

> 该示例中，子线程并未同时执行，因而未加互斥锁 <br>
> `互斥锁` 有效避免多线程互相抢夺共享变量的情况<br>

```python
import threading

# 定义全局变量
my_list = list()

# 写入数据任务
def write_data():
    for i in range(5):
        my_list.append(i)
    print("write_data:", my_list)

# 读取数据任务
def read_data():
    print("read_data:", my_list)

if __name__ == '__main__':
    # 创建写入数据的线程
    write_thread = threading.Thread(target=write_data)
    # 创建读取数据的线程
    read_thread = threading.Thread(target=read_data)

    write_thread.start()

    # 主线程等待写入线程执行完成以后代码在继续往下执行
    write_thread.join()
    print("开始读取数据啦")
    read_thread.start()

# 执行结果:

# write_data: [0, 1, 2, 3, 4]
# 开始读取数据啦
# read_data: [0, 1, 2, 3, 4]
```

</details>

<details>
<summary>使用互斥锁</summary>

| 互斥锁相关方法 | 用途 |
| --- | --- |
| mutex = threading.Lock() | 创建锁|
| mutex.acquire() | 上锁|
| mutex.release() | 释放锁|

```python
import threading

shared_val = 0
lock = threading.Lock()

def task0():
	lock.acquire()
	shared_val += 1
	print("task0: ", shared_val)
	lock.release()
	
def task1():
	lock.acquire()
	shared_val += 1
	print("task1: ", shared_val)
	lock.release()

if __name__ == "__main__":
	threading.Thread(target=task0).start()
	threading.Thread(target=task1).start()
```

</details>

<sub>[原文链接](https://blog.csdn.net/lam1006_csdn/article/details/123727136?ops_request_misc=elastic_search_misc&request_id=ddc96994f1e8e82aa542154911543c6d&biz_id=0&utm_medium=distribute.pc_search_result.none-task-blog-2~all~top_positive~default-2-123727136-null-null.142^v102^pc_search_result_base8&utm_term=python%20%E7%BA%BF%E7%A8%8B&spm=1018.2226.3001.4187 "csdn")</sub>

3. #### 信号量(semaphore)

<details>
<summary> 信号量综述</summary>

用途：`线程/进程之间的通知&同步`、`限制并发访问`

| 用途   | 初始值 | acquire() | release() |
| ---- | --- | --------- | --------- |
| 通知同步 | 0   | 等待通知      | 发送通知      |
| 并发限制 | N   | 获取资源许可    | 释放资源许可    |

| 同步机制           | 主要用途                |
| -------------- | ------------------- |
| Lock（互斥锁）      | 保证同一时间只有一个线程访问临界区   |
| Semaphore（信号量） | 计数式同步，可以通知，也可以限制并发  |
| Event（事件）      | 一个线程发出信号，其他线程等待这个信号 |

- Python 的 `Semaphore` 是计数型的，连续调用 `release()` 可以累积许可 <br>
-  `Event` 更像一个状态标志，`set()` 后一直保持触发状态，直到 `clear()`

</details>

> <details>
> <summary>线程/进程之间的通知&同步</summary>
> 
> ```python
> import threading
> import time
> 
> sem = threading.Semaphore(0)
> 
> def producer():
>     print("生产者：正在生产数据")
>     time.sleep(2)
> 
>     print("生产者：数据生产完成，发送通知")
>     sem.release()
> 
> def consumer():
>     print("消费者：等待数据")
>     sem.acquire()
> 
>     print("消费者：收到通知，开始处理数据")
> 
> threading.Thread(target=producer).start()
> threading.Thread(target=consumer).start()
> ```
>> 执行逻辑
>> 1. `信号量初始值为0, 代表没有通知，执行一次release()就加1`
>> 2. 消费者调用 `acquire()`，因为没有许可，所以阻塞等待
>> 3. 生产者完成数据生产，调用 `release()`
>> 4. 信号量增加，消费者解除阻塞，继续执行
> 
> </details>

> <details>
> <summary>限制并发访问</summary>
>
> ```python
> import threading
> import time
>
> sem = threading.Semaphore(2)
>
> def worker():
>     with sem:
>         print(f"{threading.current_thread().name} 开始执行")
>         time.sleep(2)
>         print(f"{threading.current_thread().name} 执行结束")
>
> threads = []
>
> for i in range(5):
>     t = threading.Thread(target=worker)
>     threads.append(t)
>     t.start()
>
> for t in threads:
>     t.join() # 主线程等待各个子线程结束
> ```
>
> - `Semaphore(2)`：初始化 2 个许可
> - `sem.acquire()`：获取一个许可，没有许可就阻塞等待
> - `sem.release()`：释放一个许可
> - `with sem:`：自动获取和释放许可(会阻塞， 不想阻塞就用.acquire(blocking=False) 或 .release(block=False))
>
> **因此，最多只有两个线程能同时进入 `with sem` 代码块**
>
> </details>

---

## <div align="center"><a id="10">文件处理</a> <sup>[top](#f)</sup></div>

<details>
<summary>获取文件目录地址</summary>

```python
# .parent或.parents[0]: .
# .parents[1]: ..
from pathlib import Path
BASE_DIR = Path(__file__).resolve().parent
```

---

</details>

## <div align="center"><a id="11">图形界面</a> <sup>[top](#f)</sup></div>

---

## <div align="center"><a id="12">调试</a> <sup>[top](#f)</sup></div>


### logging

| Logging常用方法 | 日志级别 | 用途 |
| --- | --- | --- |
| debug() | 10 | 调试信息 |
| info() | 20 | 普通运行信息 |
| warning()<sub>~~warn()~~</sub> | 30 | 警告信息 |
| error() | 40 | 错误信息 |
| critical() | 50 | 严重错误 |

| logging.basicConfig常用参数 | 作用 | 示例 | 默认值 | 含义 |
| --- | --- | --- | --- | --- |
| [level](#c0) | 设置日志等级 | logging.INFO | `WARNING` | 显示 WARNING 及以上 |
| [format](#c1) | 设置日志输出格式 | %(asctime)s %(message)s | `%(levelname)s:%(name)s:%(message)s` | 日志等级：名字：消息 |
| [datefmt](#c2) | 设置时间格式 | %Y-%m-%d %H:%M:%S | `None` | 不显示时间
| [filename](#c3) | 指定日志文件 | "xxx.log" | `None` | 输出到控制台 |
| [filemode](#c4) | 文件打开模式 | "a"或"w" |
| [encoding](#c5) | 日志文件编码 | "utf-8" |
| [stream](#c6) | 指定日志输出流 | sys.stdout | `sys.stderr` | 输出到标准错误流 |


<details><summary>最简示例</summary>

```python
# myapp.py
import logging
import mylib
logger = logging.getLogger(__name__) #获取一个Logger(日志记录器)对象

def main():
    #filename='myapp.log'则是把日志写进这个文件里，默认filemode='a'(追加)
    #level = logging.INFO设置最低显示级别是INFO, 因此调用debug()则不会显示
    logging.basicConfig(filename='myapp.log', level=logging.INFO) 
    logger.info('Started')
    mylib.do_something()
    logger.info('Finished')

if __name__ == '__main__':
    main()

# mylib.py
import logging
logger = logging.getLogger(__name__)

def do_something():
    logger.info('Doing something')
```

If you run myapp.py, you should see this in myapp.log:

```bash
INFO:__main__:Started
INFO:mylib:Doing something
INFO:__main__:Finished
```

</details>

<details>
<summary><c id="c0">level</c></summary>

```
logging.basicConfig(level=logging.INFO)
```

日志等级从低到高：

| 等级       | 数值 | 用途     |
| -------- | -- | ------ |
| DEBUG    | 10 | 调试信息   |
| INFO     | 20 | 正常运行信息 |
| WARNING  | 30 | 警告信息   |
| ERROR    | 40 | 错误信息   |
| CRITICAL | 50 | 严重错误   |

例如设置：

```
logging.basicConfig(level=logging.WARNING)
```

那么只会显示：

```
WARNING
ERROR
CRITICAL
```

</details>

<details>
<summary><c id="c1">format</c></summary>

```
logging.basicConfig(level=logging.INFO,
					format="%(asctime)s [%(levelname)s] %(message)s")
```

输出：

```
2026-12-03 11:20:00 [INFO] TCP服务器启动
2026-12-03 11:20:01 [WARNING] 等待客户端连接
2026-12-03 11:20:05 [ERROR] 连接失败
```

常用格式占位符：

| 占位符             | 含义        |
| --------------- | --------- |
| `%(asctime)s`   | 日志时间      |
| `%(levelname)s` | 日志等级名称    |
| `%(message)s`   | 日志内容      |
| `%(name)s`      | Logger 名称 |
| `%(filename)s`  | 文件名       |
| `%(funcName)s`  | 函数名       |
| `%(lineno)d`    | 代码行号      |
| `%(process)d`   | 进程 ID     |
| `%(thread)d`    | 线程 ID     |

</details>

<details>
<summary><c id="c2">datefmt</c></summary>

```
logging.basicConfig(level=logging.INFO,
					format="%(asctime)s [%(levelname)s] %(message)s",
					datefmt="%Y-%m-%d %H:%M:%S")
```

日志记录属性：

| 占位符              | 对应属性         | 含义        |
| ---------------- | ------------ | --------- |
| `%(asctime)s`    | `asctime`    | 日志时间      |
| `%(levelname)s`  | `levelname`  | 日志级别名称    |
| `%(message)s`    | `message`    | 日志消息      |
| `%(name)s`       | `name`       | Logger 名称 |
| `%(filename)s`   | `filename`   | 文件名       |
| `%(lineno)d`     | `lineno`     | 代码行号      |
| `%(funcName)s`   | `funcName`   | 函数名称      |
| `%(threadName)s` | `threadName` | 线程名称      |

常用时间格式：

| 格式   | 含义      |
| ---- | ------- |
| `%Y` | 四位年份    |
| `%m` | 月份      |
| `%d` | 日期      |
| `%H` | 24小时制小时 |
| `%M` | 分钟      |
| `%S` | 秒       |

</details>

<details>
<summary><c id="c3">filename</c></summary>

- `注意：指定filename后，默认输出到文件，而不是控制台。`

</details>

<details>
<summary><c id="c4">filemode</c></summary>

| 参数    | 含义               |
| ----- | ---------------- |
| `"a"` | 追加写入，保留原有内容（默认值） |
| `"w"` | 覆盖写入，每次重新创建或清空文件 |

</details>

<details>
<summary><c id="c5">encoding</c></summary>

| 参数        | 含义                      |
| --------- | ----------------------- |
| `"utf-8"` | UTF-8 编码，推荐             |
| `"gbk"`   | GBK 编码，常见于中文 Windows 环境 |

</details>

<details>
<summary><c id="c6">stream</c></summary>

```python
import sys
import logging

logging.basicConfig(
    level=logging.INFO,
    stream=sys.stdout
)
```

| 参数           | 含义             |
| ------------ | -------------- |
| `sys.stdout` | 标准输出，通常是控制台    |
| `sys.stderr` | 标准错误输出，通常也是控制台 |

</details>

---

## <div align="center"><a id="0">PYTHON</a> <sup>[top](#f)</sup></div>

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
<summary>文件打开模式</summary>

| 模式   | 英文                 | 含义              |
| ---- | ------------------ | --------------- |
| `r`  | Read               | 只读，文件必须存在       |
| `w`  | Write              | 写入，不存在则创建，存在则清空 |
| `a`  | Append             | 追加，不存在则创建       |
| `x`  | Exclusive creation | 独占创建，文件存在则报错    |
| `r+` | Read + Write       | 读写，文件必须存在       |
| `w+` | Write + Read       | 读写，存在则清空        |
| `a+` | Append + Read      | 读写，写入始终追加       |

组合使用：

| 模式   | 含义       |
| ---- | -------- |
| `rb` | 二进制只读    |
| `wb` | 二进制写入    |
| `ab` | 二进制追加    |
| `rt` | 文本只读（默认） |
| `wt` | 文本写入     |

</details>

<details>
<summary>数据类型转换</summary>

<table class="reference">
<tbody>
<tr><th>函数</th><th>描述</th></tr>
<tr valign="top">
<td><p>int(x [,base])</p></td>
<td><p>将 x 转换为一个整数</p></td>
</tr>
<tr valign="top">
<td><p>float(x)</p></td>
<td><p>将 x 转换为一个浮点数</p></td>
</tr>
<tr valign="top">
<td><p>complex(real [,imag])</p></td>
<td><p>创建一个复数</p></td>
</tr>
<tr valign="top">
<td><p>str(x)</p></td>
<td><p>将对象 x 转换为字符串</p></td>
</tr>
<tr valign="top">
<td><p>repr(x)</p></td>
<td><p>将对象 x 转换为表达式字符串</p></td>
</tr>
<tr valign="top">
<td><p>eval(str)</p></td>
<td><p>计算字符串中的有效 Python 表达式，并返回一个对象</p></td>
</tr>
<tr valign="top">
<td><p>tuple(s)</p></td>
<td><p>将序列 s 转换为一个元组</p></td>
</tr>
<tr valign="top">
<td><p>list(s)</p></td>
<td><p>将序列 s 转换为一个列表</p></td>
</tr>
<tr valign="top">
<td><p>set(s)</p></td>
<td><p>转换为可变集合</p></td>
</tr>
<tr valign="top">
<td><p>dict(d)</p></td>
<td><p>创建一个字典。d 必须是一个 (key, value) 元组序列。</p></td>
</tr>
<tr valign="top">
<td><p>frozenset(s)</p></td>
<td><p>转换为不可变集合</p></td>
</tr>
<tr valign="top">
<td><p>chr(x)</p></td>
<td><p>将一个整数转换为对应的字符</p></td>
</tr>
<tr valign="top">
<td><p>ord(x)</p></td>
<td><p>将一个字符转换为它的整数值（Unicode 码点）</p></td>
</tr>
<tr valign="top">
<td><p>hex(x)</p></td>
<td><p>将一个整数转换为十六进制字符串</p></td>
</tr>
<tr valign="top">
<td><p>oct(x)</p></td>
<td><p>将一个整数转换为八进制字符串</p></td>
</tr>
</tbody>
</table>

</details>

<details>
<summary>异常处理</summary>

> except 捕获的是指定异常类型及其所有子类，但一次异常只会匹配并执行第一个符合条件的 except <br>
> 与C++ 中的异常继承及 catch 匹配机制类似 <br>

```
Exception
  └── OSError
       └── ConnectionError
            ├── ConnectionAbortedError
            ├── ConnectionRefusedError
            └── ConnectionResetError
```

</details>

<details>
<summary>字典&元组&列表</summary>


> <details>
> <summary>zip()</summary>
> 
> - 给`zip()`传递的参数可以是任意可迭代（迭代就是可以用for循环取出来）对象，将对应位置的元素配对起来
> ```python
> keys = ("header", "length", "device_id")
> values = (170, 100, 12345)
>
> result = zip(keys, values)
>
> print(list(result))
> ```
> 输出（`zip()`返回的是zip对象， print(type(result))输出是： `<class 'zip'>`，用list()转换成元组列表）：
> ```
> [('header', 170), ('length', 100), ('device_id', 12345)]
> ```
>
> </details>

> <details>
> <summary>字典三个视图方法<sub>.keys()、.values()、.items()</sub></summary>
> 
> <br>
> 
> - ***字典视图对象设计目的***： 提供对字典键的动态查看，而不是存储一份独立的键列表。
> - `.keys()`：获取键视图（dict_keys）
> - `.values()`：获取值视图（dict_values）
> - `.items()`：获取键值对视图（dict_items）
> - 这三个返回的不是元组也不是列表，而是***字典视图对象***
> - 需要索引的话，可以通过list()或tuple()转换
> 
> | 可迭代 | 可索引 | 可修改元素 | 动态反应字典变化 |
> | --- | --- | --- | --- |
> | 是 | 否 | 否 | 是 |
> 
> </details>

> <details>
> <summary>dict()</summary>
> 
> - dict()可接受 zip对象、键值对序列
> 
> ```
> 键值对序列
> ├── 元组列表
> ├── 列表列表
> └── 元组元组
> ```
> 
> </details>

```python
import struct

frame = struct.pack(">BHIf", 0xAA, 100, 12345, 25.5)

# 事先准备字段字典
fields = {
    "header": None,
    "length": None,
    "device_id": None,
    "temperature": None
}

# 获取字典的键
keys = fields.keys()

# 解包并赋值
data = dict(zip(keys, struct.unpack(">BHIf", frame)))

print(data)
```

</details>
