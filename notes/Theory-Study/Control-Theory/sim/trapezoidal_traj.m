function tr = trapezoidal_traj(S, vmax, amax, ts)
%TRAPEZOIDAL_TRAJ  梯形速度轨迹（加速 -> 匀速 -> 减速）
%
%   tr = TRAPEZOIDAL_TRAJ(S, vmax, amax, ts)
%
%   输入：S 总位移，vmax 最大速度，amax 最大加速度，ts 采样周期
%   输出：t/s/v/a 及分段时刻 ta、tc、td 和实际峰值速度 vp
%
%   两种情况：
%     1) 距离足够，能加速到 vmax：有匀速段
%     2) 距离太短，到不了 vmax：三角形速度曲线，匀速段 tc = 0

if S <= 0
    error('S 必须为正');
end

if S >= vmax^2 / amax
    vp = vmax;
    ta = vmax / amax;
    tc = (S - vmax * ta) / vmax;
else
    vp = sqrt(S * amax);        % 三角形：加速段正好走完一半距离
    ta = vp / amax;
    tc = 0;
end
td = ta;

T = ta + tc + td;
t = (0:ts:T).';
if t(end) < T
    t = [t; T];                 %#ok<AGROW>
end

tr.t = t;
tr.s = zeros(size(t));
tr.v = zeros(size(t));
tr.a = zeros(size(t));
tr.j = zeros(size(t));

for k = 1:numel(t)
    tk = t(k);
    if tk <= ta
        tr.a(k) = amax;
        tr.v(k) = amax * tk;
        tr.s(k) = 0.5 * amax * tk^2;
    elseif tk <= ta + tc
        d = tk - ta;
        tr.a(k) = 0;
        tr.v(k) = vp;
        tr.s(k) = 0.5 * amax * ta^2 + vp * d;
    else
        d = tk - ta - tc;
        tr.a(k) = -amax;
        tr.v(k) = vp - amax * d;
        tr.s(k) = 0.5 * amax * ta^2 + vp * tc + vp * d - 0.5 * amax * d^2;
    end
end

tr.T = T;
tr.ta = ta;
tr.tc = tc;
tr.td = td;
tr.vp = vp;
tr.S = S;

end
