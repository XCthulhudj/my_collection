function selftest_trajectory()
%SELFTEST_TRAJECTORY  轨迹规划函数自检
%
%   用法（命令行）：
%     matlab -batch "selftest_trajectory"
%
%   检查：
%     1) 各规划终点位移是否等于给定 S
%     2) 速度 / 加速度 / 加加速度是否在约束内
%     3) 解析的 v/a 与数值微分是否一致
%     4) 直线 / 圆弧插补的端点、半径是否正确
%     5) 短距离（无匀速段、用不满 amax）两种情况是否正常降级

fails = {};
nPass = 0;

S = 0.100; vmax = 0.5; amax = 5; J = 100; ts = 1e-3;
tol = 1e-6;

%% ---------- 五次多项式 ----------
q = quintic_traj(S, vmax, amax, J, ts);
nPass = nPass + check(abs(q.s(end) - S) < tol, 'quintic 终点位移');
nPass = nPass + check(abs(q.v(1)) < tol && abs(q.v(end)) < tol, 'quintic 起止速度为零');
nPass = nPass + check(abs(q.a(1)) < tol && abs(q.a(end)) < tol, 'quintic 起止加速度为零');
nPass = nPass + check(integ_ok(q.t, q.v, q.s(end)-q.s(1)), 'quintic v 积分等于位移');
nPass = nPass + check(integ_ok(q.t, q.a, q.v(end)-q.v(1)), 'quintic a 积分等于速度增量');

%% ---------- 梯形 ----------
tr = trapezoidal_traj(S, vmax, amax, ts);
nPass = nPass + check(abs(tr.s(end) - S) < tol, 'trap 终点位移');
nPass = nPass + check(max(tr.v) <= vmax*(1+1e-9), 'trap 速度不超限');
nPass = nPass + check(max(abs(tr.a)) <= amax*(1+1e-9), 'trap 加速度不超限');
nPass = nPass + check(integ_ok(tr.t, tr.v, tr.s(end)-tr.s(1)), 'trap v 积分等于位移');

%% ---------- S 曲线 ----------
sc = scurve_traj(S, vmax, amax, J, ts);
nPass = nPass + check(abs(sc.s(end) - S) < 1e-6, 'scurve 终点位移');
nPass = nPass + check(max(sc.v) <= vmax*(1+1e-6), 'scurve 速度不超限');
nPass = nPass + check(max(abs(sc.a)) <= amax*(1+1e-6), 'scurve 加速度不超限');
nPass = nPass + check(max(abs(sc.j)) <= J*(1+1e-6), 'scurve 加加速度不超限');
nPass = nPass + check(integ_ok(sc.t, sc.v, sc.s(end)-sc.s(1)), 'scurve v 积分等于位移');
nPass = nPass + check(integ_ok(sc.t, sc.a, sc.v(end)-sc.v(1)), 'scurve a 积分等于速度增量');

% 距离太短：跑不到 vmax，没有匀速段
sc2 = scurve_traj(0.005, vmax, amax, J, ts);
nPass = nPass + check(abs(sc2.s(end) - 0.005) < 1e-6, 'scurve 短距离终点位移');
nPass = nPass + check(sc2.va < vmax, 'scurve 短距离峰值速度低于 vmax');
nPass = nPass + check(max(sc2.v) <= vmax*(1+1e-6), 'scurve 短距离速度不超限');

% 更短：连 amax 都用不满
sc3 = scurve_traj(0.0005, vmax, amax, J, ts);
nPass = nPass + check(abs(sc3.s(end) - 0.0005) < 1e-6, 'scurve 极短距离终点位移');
nPass = nPass + check(sc3.aa < amax, 'scurve 极短距离加速度低于 amax');

%% ---------- 直线插补 ----------
p0 = [0 0]; p1 = [0.25 0.15];
ln = line_interp(p0, p1, vmax, amax, J, ts);
nPass = nPass + check(norm(ln.pos(1,:) - p0) < 1e-9, 'line 起点');
nPass = nPass + check(norm(ln.pos(end,:) - p1) < 1e-6, 'line 终点');
d = p1 - p0;
crossv = abs((ln.pos(:,1)-p0(1))*d(2) - (ln.pos(:,2)-p0(2))*d(1)) / norm(d);
nPass = nPass + check(max(crossv) < 1e-6, 'line 所有点都在直线上');

%% ---------- 圆弧插补 ----------
c = [0.1 0.05]; r = 0.08; a0 = deg2rad(-30); a1 = deg2rad(150);
arc = arc_interp(c, r, a0, a1, vmax, amax, J, ts);
rr = sqrt(sum((arc.pos - c).^2, 2));
nPass = nPass + check(max(abs(rr - r)) < 1e-9, 'arc 半径恒定');
nPass = nPass + check(abs(arc.ang(end) - a1) < 1e-9, 'arc 终止角');
nPass = nPass + check(abs(arc.S - r*abs(a1-a0)) < 1e-9, 'arc 弧长');

%% ---------- 汇总 ----------
fprintf('\n');
if isempty(fails)
    fprintf('全部通过（%d 项检查）\n', nPass);
else
    fprintf('失败 %d 项：\n', numel(fails));
    for k = 1:numel(fails)
        fprintf('  - %s\n', fails{k});
    end
    error('自检未通过');
end

    % ---- 嵌套函数：直接改外层的 fails / nPass ----
    function n = check(cond, name)
        if cond
            fprintf('PASS  %s\n', name);
            n = 1;
        else
            fprintf('FAIL  %s\n', name);
            fails{end+1} = name; %#ok<AGROW>
            n = 1;
        end
    end
end

% ======================================================================
function ok = integ_ok(t, y, target)
%INTEG_OK  对速度/加速度积分，看是否等于位移/速度增量
val = trapz(t, y);
ok  = abs(val - target) <= 1e-4 * max(1, abs(target));
end
