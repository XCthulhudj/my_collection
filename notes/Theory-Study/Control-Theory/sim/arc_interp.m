function tr = arc_interp(c, r, ang0, ang1, vmax, amax, jmax, ts)
%ARC_INTERP  圆弧插补（沿弧长用五次多项式做时间参数化）
%
%   tr = ARC_INTERP(c, r, ang0, ang1, vmax, amax, jmax, ts)
%
%   输入：
%     c       - 圆心 [cx cy]
%     r       - 半径
%     ang0/ang1 - 起始角、终止角（弧度，正角为逆时针）
%     vmax/amax/jmax - 运动约束，ts 采样周期
%
%   输出 struct tr：
%     t     - 时间
%     pos   - N×2 的圆弧上的点
%     ang   - 各时刻对应的圆心角
%     sigma - 归一化参数 0 -> 1
%     v, a  - 沿弧长的速度、加速度
%     S     - 弧长 r*|ang1-ang0|
%
%   原理：弧长 L = r*|Δang|，先把 L 用五次多项式规划好，
%         再换算成角度：ang = ang0 + sigma*(ang1-ang0)。

c = c(:).';
if numel(c) ~= 2
    error('圆心必须是二维坐标');
end
if r <= 0
    error('半径必须为正');
end
if ang1 == ang0
    error('起止角不能相同');
end

S = r * abs(ang1 - ang0);
tr = quintic_traj(S, vmax, amax, jmax, ts);

tr.sigma = tr.s / S;
tr.ang = ang0 + tr.sigma * (ang1 - ang0);
tr.pos = c + r * [cos(tr.ang), sin(tr.ang)];
tr.S = S;
tr.L = S;
tr.r = r;
tr.c = c;

end
