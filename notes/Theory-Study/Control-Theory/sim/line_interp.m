function tr = line_interp(p0, p1, vmax, amax, jmax, ts)
%LINE_INTERP  直线插补（用五次多项式做时间参数化）
%
%   tr = LINE_INTERP(p0, p1, vmax, amax, jmax, ts)
%
%   输入：
%     p0, p1 - 起点、终点坐标（1×n，二维或三维都行）
%     vmax/amax/jmax - 运动约束，ts 采样周期
%
%   输出 struct tr：
%     t      - 时间
%     pos    - N×n 的坐标
%     sigma  - 归一化路径参数（0 -> 1），等于 s / S
%     v, a   - 沿路径的速度、加速度
%     S, T   - 直线长度、总时间
%
%   原理：s ∈ [0, S] 用五次多项式给出（零速零加速度起停），
%         再把 s 归一化成 sigma，按 p(sigma) = p0 + sigma*(p1-p0) 取点。

p0 = p0(:).';
p1 = p1(:).';
if numel(p0) ~= numel(p1)
    error('起点和终点维数必须一致');
end

dp = p1 - p0;
S  = norm(dp);
if S == 0
    error('起点和终点重合');
end
dirVec = dp / S;

tr = quintic_traj(S, vmax, amax, jmax, ts);
tr.sigma = tr.s / S;
tr.pos = p0 + tr.sigma(:) * dp;   % 注意：位移按 (p1-p0) 缩放，不是按单位方向
tr.dir = dirVec;
tr.S = S;

end
