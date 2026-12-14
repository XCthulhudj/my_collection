function tr = quintic_traj(S, vmax, amax, jmax, ts)
%QUINTIC_TRAJ  五次多项式轨迹规划（零速、零加速度起停）
%
%   tr = QUINTIC_TRAJ(S, vmax, amax, jmax, ts)
%
%   输入：
%     S     - 总位移（>0）
%     vmax  - 系统允许的最大速度
%     amax  - 系统允许的最大加速度
%     jmax  - 系统允许的最大加加速度（跃度）
%     ts    - 采样周期
%
%   输出 struct tr：
%     t, s, v, a, j - 时间、位移、速度、加速度、加加速度
%     T             - 运动总时间
%
%   思路：先按三个约束各算一个时间，取最大者作为总时间，
%   再解五次多项式系数，保证 s(0)=0、s(T)=S、起止速度/加速度均为 0。
%
%   T_v = 15*S/(8*vmax)
%   T_a = sqrt(10*S/(sqrt(3)*amax))
%   T_j = (60*S/jmax)^(1/3)

if S <= 0
    error('S 必须为正');
end

Tv = 15 * S / (8 * vmax);
Ta = sqrt(10 * S / (sqrt(3) * amax));
Tj = (60 * S / jmax)^(1/3);
T  = max([Tv, Ta, Tj]);

t = (0:ts:T).';
if t(end) < T
    t = [t; T];                 %#ok<AGROW>  补齐终点
end

tau = t / T;
tr.t = t;
tr.s = S * (10*tau.^3 - 15*tau.^4 + 6*tau.^5);
tr.v = S * (30*tau.^2 - 60*tau.^3 + 30*tau.^4) / T;
tr.a = S * (60*tau - 180*tau.^2 + 120*tau.^3) / T^2;
tr.j = S * (60 - 360*tau + 360*tau.^2) / T^3;

tr.T = T;
tr.Tv = Tv;
tr.Ta = Ta;
tr.Tj = Tj;
tr.S = S;

end
