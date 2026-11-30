#!/usr/bin/env python
"""MuJoCo API 自检：打印本机版本、常用数组形状、viewer 接口是否存在。

用法：
    python api_probe.py

用途是配合 notes/mujoco/README.md 第 7 节，确认本机的 MuJoCo 提供了哪些接口，
以及各数组的形状（版本不同可能微调）。不需要图形界面。
"""

import mujoco

XML = """
<mujoco>
  <option timestep="0.002"/>
  <worldbody>
    <body name="board" pos="0 0 0.1">
      <geom name="g_board" type="box" size="0.2 0.1 0.01" material="plywood"/>
    </body>
    <body name="x_carriage" pos="0 0 0.2">
      <joint name="jx" type="slide" range="-1 1" axis="1 0 0"/>
      <geom name="g_cyl" type="cylinder" size="0.01 0.05 0.0"/>
      <site name="focus" pos="0 0 0.05" size="0.005" rgba="1 0 0 1"/>
      <light name="spot" pos="0 0 0.1" type="spot" active="true" cutoff="45"/>
      <camera name="cam0" pos="1 0 0" xyaxes="0 1 0 -1 0 0"/>
    </body>
  </worldbody>
  <asset>
    <material name="plywood" rgba="0.8 0.6 0.4 1"/>
  </asset>
  <actuator>
    <position name="act_x" joint="jx" kp="100"/>
  </actuator>
  <keyframe>
    <key name="home" qpos="0.5"/>
  </keyframe>
</mujoco>
"""

spec = mujoco.MjSpec.from_string(XML)

print(f"MuJoCo 版本: {mujoco.__version__}")
print(f"spec.geom('g_cyl').id 编译前: {spec.geom('g_cyl').id}   （-1 表示还没分配）")

m = spec.compile()
d = mujoco.MjData(m)
print(f"spec.geom('g_cyl').id 编译后: {spec.geom('g_cyl').id}")

print("\n[MjModel] 数量")
for name in ("nq", "nv", "nu", "ngeom", "nsite", "nlight", "nkey", "nmat", "nbody"):
    print(f"  m.{name} = {getattr(m, name)}")

print("\n[MjModel] 数组形状")
for name in ("geom_pos", "geom_quat", "geom_size", "mat_rgba", "mat_emission",
             "site_rgba", "light_active", "body_mass", "dof_damping",
             "jnt_range", "actuator_ctrlrange", "key_qpos"):
    print(f"  m.{name}: {getattr(m, name).shape}")

print(f"\n[MjModel] m.opt.timestep = {m.opt.timestep}")
print(f"[MjModel] 便捷访问器 m.geom('g_board').id = {m.geom('g_board').id}")
print(f"[索引] mj_name2id(..., 'g_board') = "
      f"{mujoco.mj_name2id(m, mujoco.mjtObj.mjOBJ_GEOM, 'g_board')}")

print("\n[MjData] 数组形状")
for name in ("qpos", "qvel", "ctrl", "xpos", "site_xpos", "geom_xpos", "sensordata"):
    print(f"  d.{name}: {getattr(d, name).shape}")

print("\n[函数]")
for name in ("mj_forward", "mj_step", "mj_step1", "mj_step2", "mj_resetData",
             "mj_resetDataKeyframe", "mj_kinematics", "mj_jacSite",
             "mj_inverse", "mj_energyPos"):
    print(f"  mujoco.{name}: {'有' if hasattr(mujoco, name) else '没有'}")

print("\n[可视化]")
for name, obj in (("MjvCamera", mujoco.MjvCamera()),
                  ("MjvOption", mujoco.MjvOption())):
    attrs = [a for a in ("lookat", "distance", "azimuth", "elevation", "flags")
             if hasattr(obj, a)]
    print(f"  {name}: {attrs}")
print(f"  Renderer 默认 max_geom: 10000")

try:
    import mujoco.viewer  # noqa: F401

    for attr in ("cam", "opt", "lock", "sync", "set_texts", "set_figures",
                 "clear_figures", "user_scn", "perturb", "is_running", "close"):
        mark = "有" if hasattr(mujoco.viewer.Handle, attr) else "没有"
        print(f"  Handle.{attr}: {mark}")
except Exception as exc:  # 没装图形后端时可能导入失败
    print(f"  viewer 导入失败: {exc}")
