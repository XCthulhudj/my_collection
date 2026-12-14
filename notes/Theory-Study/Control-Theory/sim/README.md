# 轨迹规划 MATLAB 程序

对应笔记：[trajectory-planning.md](../trajectory-planning.md)。每个 `.m` 文件都可独立调用，`demo_trajectory.m` 一次跑完全部并出图。

已在 MATLAB R2025b 上实测：`selftest_trajectory` 26 项检查全部通过，`demo_trajectory` 可正常出 6 张图。

## 文件

| 文件 | 对应笔记章节 | 作用 |
|---|---|---|
| `quintic_traj.m` | 0 / 5 节 | 五次多项式规划：由 vmax/amax/jmax 算 `T_v`、`T_a`、`T_j` 取最大作为总时间，输出 s/v/a/j |
| `trapezoidal_traj.m` | 1 节 | 梯形速度：加速→匀速→减速；距离不够时自动退化成三角形速度曲线 |
| `scurve_traj.m` | 2 节 | 七段 S 曲线：加加速→匀加速→减加速→匀速→加减速→匀减速→减减速，含 J 分段函数 |
| `line_interp.m` | 3 节 | 直线插补：`p(s)=p0+s(p1-p0)`，用五次多项式对 s 做时间参数化 |
| `arc_interp.m` | 4 节 | 圆弧插补：弧长 `L=r|Δang|`，同样用五次多项式参数化，再换算成角度 |
| `demo_trajectory.m` | 全部 | 演示脚本：6 张图（五种曲线、梯形、S 曲线、三者对比、直线、圆弧） |
| `selftest_trajectory.m` | — | 自检：终点位移、速度/加速度/加加速度是否超限、积分一致性、插补端点和半径 |

> `trapezoidal_v.m` 是空文件（原有占位），没有改动；需要的功能已写在 `trapezoidal_traj.m` 里。

## 使用

```matlab
% 1. 直接看全部效果
demo_trajectory

% 2. 自检（命令行跑也可以）
matlab -batch "selftest_trajectory"

% 3. 单独调用某个规划
S = 0.1; vmax = 0.5; amax = 5; J = 100; ts = 1e-3;

q  = quintic_traj(S, vmax, amax, J, ts);   % 五次多项式
tr = trapezoidal_traj(S, vmax, amax, ts);  % 梯形
sc = scurve_traj(S, vmax, amax, J, ts);    % 七段 S 曲线

ln  = line_interp([0 0], [0.25 0.15], vmax, amax, J, ts);      % 直线
arc = arc_interp([0.1 0.05], 0.08, -pi/6, 5*pi/6, vmax, amax, J, ts);  % 圆弧
```

统一约定：位移单位 m，速度 m/s，加速度 m/s²，加加速度 m/s³，时间 s。

## 几个实现要点

**S 曲线的三段加速（每段时长 T1/T2/T1）**

- 先判断能不能用满 `amax`：
  - `va ≤ amax²/J` 时用不满，`aa = sqrt(va*J)`、`T2 = 0`；
  - 否则 `aa = amax`、`T1 = amax/J`、`T2 = va/aa - T1`。
- 加速走过的距离：`s1 = J·T1³/6`，`s2 = v1·T2 + ½aa·T2²`，`s3 = va·T1 - s1`。
- 若 `2*s_acc(vmax) ≤ S` 有匀速段，`T4 = (S - 2·s_acc)/vmax`；否则二分求实际峰值速度 `va`，使 `2*s_acc(va) = S`（此时没有匀速段）。

**五次多项式**

`s(τ) = S(10τ³ - 15τ⁴ + 6τ⁵)`，`τ = t/T`。求导即得
`v = S(30τ² - 60τ³ + 30τ⁴)/T`、`a = S(60τ - 180τ² + 120τ³)/T²`、`j = S(60 - 360τ + 360τ²)/T³`。

**插补**

直线：`pos = p0 + σ·(p1 - p0)`（σ 是归一化位移，注意别乘单位方向向量，否则量纲变成 1 m）。
圆弧：`ang = ang0 + σ·(ang1 - ang0)`，`pos = c + r·[cosθ sinθ]`。

## 自检原理

不比对数值微分（速度/加速度在分段点有拐点，中心差分会误报），而是校验**积分一致性**：

```text
∫v dt ≈ Δs，∫a dt ≈ Δv
```

再加上约束检查（`max v ≤ vmax`、`max|a| ≤ amax`、`max|j| ≤ J`）和插补几何检查（端点、半径、弧长）。

## 待补

笔记第 6 节「速度前瞻」还没有内容，等写了再加对应的 `lookahead_*.m`。
