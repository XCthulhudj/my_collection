%% demo_trajectory.m —— 轨迹规划演示（对应 trajectory-planning.md 第 0~5 节）
%
% 依次生成并绘制：
%   1) 五次多项式
%   2) 梯形速度
%   3) 七段 S 曲线
%   4) 三者速度 / 加速度对比
%   5) 直线插补（XY 平面）
%   6) 圆弧插补（XY 平面）
%
% 直接按 F5 运行即可。想在无界面模式下把图存成 PNG，把 saveDir 改成目录即可。

clear; clc; close all;

saveDir = '';          % 例如 'out'，为空则只显示不保存

%% 公共参数（按自己的机构修改）
S     = 0.100;         % 总位移 0.1 m
vmax  = 0.500;         % 最大速度 0.5 m/s
amax  = 5.000;         % 最大加速度 5 m/s^2
J     = 100.0;         % 加加速度 100 m/s^3
ts    = 1e-3;          % 采样周期 1 ms

%% 1. 五次多项式
q = quintic_traj(S, vmax, amax, J, ts);

figure('Name', '1. 五次多项式');
subplot(4,1,1); plot(q.t, q.s*1e3);  ylabel('s / mm');  grid on; title(sprintf('五次多项式（T = %.3f s）', q.T));
subplot(4,1,2); plot(q.t, q.v);      ylabel('v / (m/s)'); grid on;
subplot(4,1,3); plot(q.t, q.a);      ylabel('a / (m/s^2)'); grid on;
subplot(4,1,4); plot(q.t, q.j);      ylabel('j / (m/s^3)'); xlabel('t / s'); grid on;

%% 2. 梯形速度
trap = trapezoidal_traj(S, vmax, amax, ts);

figure('Name', '2. 梯形速度');
subplot(4,1,1); plot(trap.t, trap.s*1e3); ylabel('s / mm');  grid on; title(sprintf('梯形速度（T = %.3f s，匀速段 %.3f s）', trap.T, trap.tc));
subplot(4,1,2); plot(trap.t, trap.v);     ylabel('v / (m/s)'); grid on;
subplot(4,1,3); plot(trap.t, trap.a);     ylabel('a / (m/s^2)'); grid on;
subplot(4,1,4); plot(trap.t, trap.j);     ylabel('j / (m/s^3)'); xlabel('t / s'); grid on;

%% 3. 七段 S 曲线
sc = scurve_traj(S, vmax, amax, J, ts);

figure('Name', '3. S 曲线');
subplot(4,1,1); plot(sc.t, sc.s*1e3); ylabel('s / mm');  grid on;
title(sprintf('S 曲线（T = %.3f s，峰值速度 %.3f m/s）', sc.T, sc.va));
subplot(4,1,2); plot(sc.t, sc.v);     ylabel('v / (m/s)'); grid on;
hold on; yline(sc.va, '--');
subplot(4,1,3); plot(sc.t, sc.a);     ylabel('a / (m/s^2)'); grid on;
hold on; yline(sc.aa, '--'); yline(-sc.aa, '--');
subplot(4,1,4); plot(sc.t, sc.j);     ylabel('j / (m/s^3)'); xlabel('t / s'); grid on;

%% 4. 对比：速度与加速度
figure('Name', '4. 三种规划对比');
subplot(2,1,1); hold on; grid on;
plot(q.t,    q.v,    'LineWidth', 1.2);
plot(trap.t, trap.v, 'LineWidth', 1.2);
plot(sc.t,   sc.v,   'LineWidth', 1.2);
ylabel('v / (m/s)'); legend('五次多项式', '梯形', 'S 曲线', 'Location', 'best');
title('速度对比');

subplot(2,1,2); hold on; grid on;
plot(q.t,    q.a,    'LineWidth', 1.2);
plot(trap.t, trap.a, 'LineWidth', 1.2);
plot(sc.t,   sc.a,   'LineWidth', 1.2);
ylabel('a / (m/s^2)'); xlabel('t / s'); legend('五次多项式', '梯形', 'S 曲线', 'Location', 'best');
title('加速度对比（S 曲线处处连续，梯形有阶跃）');

%% 5. 直线插补
p0 = [0.00, 0.00];
p1 = [0.25, 0.15];      % 长度约 0.29 m
ln = line_interp(p0, p1, vmax, amax, J, ts);

figure('Name', '5. 直线插补');
plot(ln.pos(:,1), ln.pos(:,2), 'o-', 'MarkerSize', 2); grid on; axis equal;
hold on; plot([p0(1) p1(1)], [p0(2) p1(2)], 'k--');
xlabel('x / m'); ylabel('y / m');
title(sprintf('直线插补：S = %.3f m，T = %.3f s', ln.S, ln.T));

%% 6. 圆弧插补
c   = [0.10, 0.05];
r   = 0.08;
a0  = deg2rad(-30);
a1  = deg2rad(150);
arc = arc_interp(c, r, a0, a1, vmax, amax, J, ts);

figure('Name', '6. 圆弧插补');
plot(arc.pos(:,1), arc.pos(:,2), 'o-', 'MarkerSize', 2); grid on; axis equal;
hold on;
th = linspace(a0, a1, 200);
plot(c(1) + r*cos(th), c(2) + r*sin(th), 'k--');
plot(c(1), c(2), 'k+');
xlabel('x / m'); ylabel('y / m');
title(sprintf('圆弧插补：弧长 %.3f m，T = %.3f s', arc.S, arc.T));

%% 保存图片（可选）
if ~isempty(saveDir)
    if ~exist(saveDir, 'dir'), mkdir(saveDir); end
    figs = findobj('Type', 'figure');
    for k = 1:numel(figs)
        fname = fullfile(saveDir, sprintf('traj_fig%d.png', numel(figs) - k + 1));
        exportgraphics(figs(k), fname, 'Resolution', 150);
    end
    fprintf('图片已保存到 %s\n', saveDir);
end
