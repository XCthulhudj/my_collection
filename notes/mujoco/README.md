# MuJoCo 常用 API

[← 返回笔记索引](../README.md)

以 **MuJoCo 4.0.1** 为准（本机实测过，接口在 3.x 上也基本一致）。按"从建模到画面"的顺序分五层，最后给一张「脚本里每行代码对应哪个 API」的对照表。

## 0. 三层核心对象

```text
MjSpec   可编辑的“模型源码”：加 geom/material/light，按名字取 body，最后 compile()
   │ compile()
   ▼
MjModel  编好的只读模型：尺寸、参数、默认位姿、材质…（结构改了要重新 compile）
   │ MjData(m)
   ▼
MjData   一次仿真的全部状态：qpos/qvel/ctrl/坐标/传感器/接触…（每步被 mj_step 改写）
```

```python
import mujoco

spec = mujoco.MjSpec.from_file("x.xml")   # 也可以 from_string(...)
spec.body("x_carriage").add_geom()        # 按名字取 body，往上挂东西
m = spec.compile()
d = mujoco.MjData(m)
```

一句话分工：**MjSpec 改结构 → MjModel 查参数/改外观 → MjData 读状态/跑仿真**。

## 1. 建模层：MjSpec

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

## 2. 模型层：MjModel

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

4.x 还有便捷访问器（实测存在）：`m.geom("board").id`、`m.body("x_carriage")`、`m.site(...)`、`m.material(...)`、`m.light(...)`、`m.camera(...)`。

> 性能提示：循环里反复 `mj_name2id` 会慢，正确姿势是**启动时查一次存成整数**，之后全用下标访问。

## 3. 状态层：MjData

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

### 三个必须分清的函数

```python
mujoco.mj_forward(m, d)     # 只算派生量（xpos/site_xpos/接触），不积分、不推进时间
mujoco.mj_step(m, d)        # 一步完整仿真：力→加速度→积分→time += dt
mujoco.mj_step(m, d, n)     # 连走 n 步（自己写循环时开销更小）
mujoco.mj_resetData(m, d)   # 状态清零（R 键回零 = 它 + mj_forward）
mujoco.mj_resetDataKeyframe(m, d, k)   # 载入第 k 个 keyframe
```

要在自己的控制循环里读接触力、改力，分两步：`mj_step1`（算到加速度）→ 读/改 → `mj_step2`（积分）。普通回放用不到。

其他值得知道：

```python
mujoco.mj_kinematics(m, d)                      # 只算位置（比 forward 便宜）
mujoco.mj_jacSite(m, d, jacp, jacr, site_id)    # 站点雅可比：关节速度→笛卡尔速度
mujoco.mj_inverse(m, d)                         # 逆动力学（给 qacc 求 qfrc）
mujoco.mj_energyPos(m, d)                       # 势能
```

## 4. 可视化层

### 4.1 被动 viewer（自己驱动循环）

```python
with mujoco.viewer.launch_passive(m, d, key_callback=on_key) as v:
    v.cam.lookat[:] = (x, y, z)
    v.cam.distance, v.cam.azimuth, v.cam.elevation = 1.75, 128, -34
    while v.is_running():
        with v.lock():                 # 改 m/d 期间持锁（渲染线程在另一头读）
            mujoco.mj_step(m, d)
        v.sync()                       # 把状态刷给渲染端
```

`Handle` 上的接口（4.0.1 实测全部存在）：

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

`key_callback` 拿到的是 **GLFW 键码**：`32`=空格、`67/99`=C、`82/114`=R、`256`=Esc。

### 4.2 阻塞式 viewer

`mujoco.viewer.launch(m, d)`：它自己跑主循环，你只能靠回调插手，适合快速看模型。

### 4.3 离屏渲染（出 PNG，不需要窗口）

```python
r = mujoco.Renderer(m, height=600, width=800, max_geom=10000)
cam = mujoco.MjvCamera()
cam.lookat[:] = (-0.40, 0.20, 0.0)
cam.distance, cam.azimuth, cam.elevation = 0.55, 90, -75
r.update_scene(d, camera=cam)          # 也可 scene_option=mujoco.MjvOption()
img = r.render()                       # (h, w, 3) uint8
r.close()
```

> `max_geom` 默认 **10000**（实测签名确认）：超了会**静默丢 geom**，不报错。要么调大，要么自己搭 `MjvScene(maxgeom=N)` + `mjr_render`。

## 5. 脚本里每一行对应哪个 API

| 脚本里的写法 | 层 | 作用 |
|---|---|---|
| `mujoco.MjSpec.from_file(...)` | 建模 | 读原 XML，不动磁盘文件 |
| `spec.materials` / `spec.add_material(...)` | 建模 | 先查重再新增，避免 `repeated name` |
| `spec.worldbody.add_geom(...)` + `mjtGeom.mjGEOM_BOX` | 建模 | 工件板 |
| `spec.body("x_carriage").add_geom(...)` | 建模 | 激光束挂在光头下，随光头移动 |
| `body.add_site(...)` + `mjtGeom.mjGEOM_SPHERE` | 建模 | 焦点红点 |
| `body.add_light(...)` + `mjtLightType.mjLIGHT_SPOT` | 建模 | 光斑（注意用 `type`，不是 `directional`） |
| `spec.compile()` | 建模 | 生成 MjModel |
| `mj_name2id(...)` ×（材质/site/light/几千个标记点） | 索引 | 拿到 id 后全用下标，比按名字查快得多 |
| `m.mat_rgba` / `m.mat_emission` | 外观 | 束体亮灭 = 改 alpha + 自发光 |
| `m.site_rgba` / `m.light_active` | 外观 | 焦点红点、光斑灯开关 |
| `d.site_xpos[site]` | 状态 | 焦点世界坐标（烧痕落点） |
| `m.geom_pos[mark] = ...` | 状态 | 把标记点从地板下挪到板面 |
| `mj_forward(m, d)` | 计算 | R/C 之后刷新派生量 |
| `mj_step(m, d)` | 计算 | 推进仿真（`m.opt.timestep = 0.002` → 250 µs 一步） |
| `mj_resetData(m, d)` | 计算 | R 键回零 |
| `launch_passive(...)` + `v.lock()` / `v.sync()` / `v.set_texts(...)` | 可视化 | 实时窗口 + HUD |
| `MjvCamera` + `Renderer.update_scene/render` | 可视化 | 出 PNG（无窗口） |

## 6. 七个会咬人的点

1. **`site_xpos` / `geom_xpos` 不是自动更新的**：`mj_step` 之后才是本步的值；只改 `m.geom_pos` 不 `mj_forward`，`d.geom_xpos` 还是旧的（渲染读 model 的 pos，所以画面会动、数据不动）。
2. **改 `m.mat_rgba[i]` 要整个写回**：`rgba = m.mat_rgba[i]` 拿到的是临时视图，改完必须 `m.mat_rgba[i] = rgba`。
3. **viewer 与主线程的竞态**：`mj_step` 必须包在 `v.lock()` 里，否则偶发 `mj_copyDataVisual: attempting to copy mjData while stack is in use`。
4. **`ctrl` 是目标不是力**：`position` 执行器（`kp=100`）给出的是目标位置，实际位置滞后约 `(kv + 阻尼) / kp` 秒——这解释了"走快了轨迹被拉弯"。
5. **实时性要自己控**：MuJoCo 不带节拍，无界面下能跑到 180 倍实时；`timestep` 只决定每步多长，不决定跑多快；要实时就自己 `sleep` 补差。
6. **`launch_passive` 必须在主线程**（macOS 还要用 `mjpython`）；Windows 上放进 `if __name__ == "__main__":` 即可。
7. **HUD 没中文字形**：`set_texts` 里写中文会显示方块，用英文。

## 7. 本机验证记录（4.0.1）

自检脚本：[example/api_probe.py](example/api_probe.py)。用本机的固定虚拟环境跑：

```powershell
& "C:\Users\.venvs\ai_env\Scripts\python.exe" notes\mujoco\example\api_probe.py
```

它会打印本机 MuJoCo 版本、各数组形状、viewer 接口是否存在。

已确认的要点：

- `MjSpec.from_file / from_string`、`spec.body()/geom()/site()`、`add_geom/add_site/add_light/add_camera`、`spec.compile()`、`spec.to_xml()/copy()` 都存在；
- `m.nq/nv/nu/ngeom/nsite/nlight/nkey`、`m.opt.*`、`m.geom_*`、`m.mat_rgba/emission`、`m.body_*`、`m.jnt_range/actuator_ctrlrange`、`m.key_qpos/ctrl` 形状与上表一致；
- `mj_step` 第三个参数确实是 `nstep`；`mj_step1/2`、`mj_jacSite`、`mj_inverse`、`mj_energyPos` 都在；
- `MjvCamera` 五个字段、`MjvOption.flags`、`Renderer(max_geom=10000)`、`viewer.launch_passive/launch` 以及 `Handle` 的 14 个成员全部存在；
- `mjtLightType.mjLIGHT_SPOT`、`mjtGeom.mjGEOM_CYLINDER`、`mjtObj.mjOBJ_GEOM/BODY` 常量可正常引用。

两个额外发现（已写进第 1、5 节）：

- `spec.geom("x").id` **compile 前恒为 -1**，compile 后才有值——别在 compile 前拿它当索引；
- 灯的 `target` 必须是**已存在的 body 名**，填坐标会直接编译失败。

安装见 [软件安装记录 · MuJoCo](../../app/README.md)；XML 具体怎么写见 [MuJoCo XML 笔记](../mujoco-xml/README.md)（本文讲 Python 侧 API，那篇讲 MJCF 标签）。
