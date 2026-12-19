# simulation

仿真相关示例，包含 MATLAB 与 MuJoCo 两个子目录，均为个人练习代码，按子目录分别维护。

## 目录结构

```
simulation/
├── matlab/        # .m 脚本：机械臂建模与 MLP 拟合（需 MATLAB）
└── mujoco/        # Python + MuJoCo：2D 龙门激光仿真
    ├── src/
    │   ├── co2_gantry_package/   # 模型构建、标记点、控制、协议、TCP 服务
    │   ├── examples/             # 可执行示例（co2_gantry.py / demo.py）
    │   └── start_simulation.bat  # 启动脚本（见下方「已知问题」）
    └── xml_module/               # MuJoCo XML 模型（co2_laser_xy_gantry.xml 等）
```

## matlab/

| 文件 | 内容 |
|---|---|
| `axis_arm_mdh.m` | 六轴机械臂改进 D-H（MDH）建模，基于 Peter Corke 的 Robotics Toolbox for MATLAB（RTB v10） |
| `my_axis_arm_mdh.m` | 同上思路的手写版本（不依赖 RTB，自行实现正运动学/工作空间） |
| `six_axis_arm_mdh.m` | 改进 D-H（MDH / Craig）建模、正逆运动学与工作空间，使用 MATLAB Robotics System Toolbox |
| `ikinematics.m` | 逆运动学求解示例（配合 MDH 参数） |
| `Jacobian_method.m` | 由 MDH 参数计算雅可比矩阵，长度单位 mm、角度单位 rad |
| `rotation_error_vector.m` | 由 3×3 旋转矩阵求 3×1 旋转误差向量（单位 rad） |
| `MLP_XOR.m` | MLP 手写实现：2 输入 → 4 隐藏神经元 → 1 输出，任务 XOR |
| `MLP_X_SQARE.m` | MLP 直观拟合仿真（拟合 $y = x^2$） |

运行方式：在本机 MATLAB 中打开对应目录并运行脚本即可。其中 `axis_arm_mdh.m` 需要安装 RTB v10，`six_axis_arm_mdh.m` 需要 Robotics System Toolbox，其余脚本仅用基础 MATLAB。

> 脚本带中文注释，均为 UTF-8 编码，MATLAB R2025b 可直接打开。

## mujoco/

2D 龙门 + 激光标记仿真：MuJoCo 建模、被动视图（`launch_passive`）、按键盘空格切换激光、按路径点移动龙门并留下标记，同时开一个 TCP 服务端供外部指令接入。

### 模块说明

| 文件 | 内容 |
|---|---|
| `src/co2_gantry_package/model.py` | 从 `xml_module/co2_laser_xy_gantry.xml` 编译模型，追加台面、激光束、焦点、光源与 4000 个标记几何体 |
| `src/co2_gantry_package/marker.py` | `Marker` 类：控制激光开关与标记点落点 |
| `src/co2_gantry_package/control.py` | `point_run()` 等路径点运动控制 |
| `src/co2_gantry_package/shared.py` | 线程间共享的队列与信号量 |
| `src/co2_gantry_package/protocol.py` | 通信协议定义与报文解析（含 CRC32C 校验） |
| `src/co2_gantry_package/crc32c.py` | CRC32C 计算 |
| `src/co2_gantry_package/tcp_4241.py` | `TcpServer`，监听 `127.0.0.1:4241` |
| `src/examples/co2_gantry.py` | 主示例：线程同时跑仿真视图与 TCP 服务 |
| `src/examples/demo.py` | Python 线程与锁的最小示例（与 MuJoCo 无关） |
| `xml_module/co2_laser_xy_gantry.xml` | 龙门 + 激光主模型 |
| `xml_module/laser.xml`、`xml_module/demo.xml` | 辅助/测试用 XML |

### 依赖

- Python 3.13（仓库虚拟环境 `.venv`），需要 `mujoco`、`numpy`（当前环境已安装）。
- 需要可用于显示 OpenGL 窗口的桌面环境，仿真使用 `mujoco.viewer.launch_passive`。

### 运行

在 `src` 目录下执行，保证 `co2_gantry_package` 与 `examples` 在导入路径中：

```powershell
cd code\simulation\mujoco\src
..\..\..\..\.venv\Scripts\python.exe -m examples.co2_gantry
```

等价地，先激活仓库根目录的虚拟环境再运行 `python -m examples.co2_gantry`。启动后 `127.0.0.1:4241` 会开始监听，视图窗口内按空格切换激光标记。

### 已知问题

- `src/start_simulation.bat` 目前不能直接运行，原因有两点（未改动该文件，待确认后再修）：
  1. 第 3 行 `call ..\.venv\Scripts\activate.bat` 指向 `src` 的上一级目录，而虚拟环境在仓库根目录（需再向上 4 层）。
  2. 第 5 行 `python -m examples.test_demo` 引用的 `examples/test_demo.py` 在仓库中不存在（`src/examples/__pycache__/` 里残留有 `test_demo.*.pyc`，说明源码未提交或已删除）。
- `src` 下残留 `__pycache__/` 目录，属于本地缓存，不影响运行。

## 备注

- 本目录仅作示例收藏，未纳入根目录的链接检查范围之外的额外校验；MATLAB 脚本未在本机实际运行验证，MuJoCo 示例已在当前环境做过模型编译检查。
- 相关笔记：[MuJoCo XML 笔记](../../notes/Programming-Language/mujoco-xml/README.md)、[Python 笔记](../../notes/Programming-Language/python/README.md)。
