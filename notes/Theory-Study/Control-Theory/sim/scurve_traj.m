function tr = scurve_traj(S, vmax, amax, J, ts)
%SCURVE_TRAJ  七段 S 形速度曲线轨迹规划
%
%   tr = SCURVE_TRAJ(S, vmax, amax, J, ts)
%
%   输入：S 总位移、vmax 最大速度、amax 最大加速度、J 加加速度、ts 采样周期
%   输出：t/s/v/a/j 以及各段时长 T1..T7 和实际峰值速度 va
%
%   七段：
%     T1 加加速 -> T2 匀加速 -> T3 减加速 -> T4 匀速
%     -> T5 加减速 -> T6 匀减速 -> T7 减减速
%
%   规划思路：
%     1) 先假定能跑到 vmax，算出「加速到 vmax 需要的距离」；
%     2) 若 2*该距离 <= S，说明有匀速段，T4 = (S - 2*距离)/vmax；
%     3) 否则距离不够，二分求实际峰值速度 va，使 2*加速距离(va) = S，T4 = 0；
%     4) 加速段内部还要判断能不能用满 amax：
%          va <= amax^2/J 时 aa = sqrt(va*J)（T2 = 0，直接用不满 amax）
%          否则 aa = amax，T1 = amax/J，T2 = va/aa - T1
%
%   加速度分段函数（tau 为相对该段起点的时间）：
%     段1: a =  J*tau
%     段2: a =  aa
%     段3: a =  aa - J*tau
%     段5: a = -J*tau
%     段6: a = -aa
%     段7: a = -aa + J*tau

if S <= 0
    error('S 必须为正');
end

% ---------- 1. 确定峰值速度与分段时长 ----------
sa_max = accel_dist(vmax, amax, J);      % 加速到 vmax 需要的距离
if 2 * sa_max <= S
    va = vmax;
    T4 = (S - 2 * sa_max) / va;
else
    lo = 0; hi = vmax;                   % 距离不够，二分找实际峰值速度
    for it = 1:200
        mid = 0.5 * (lo + hi);
        if 2 * accel_dist(mid, amax, J) < S
            lo = mid;
        else
            hi = mid;
        end
    end
    va = 0.5 * (lo + hi);
    T4 = 0;
end

[~, ph] = accel_dist(va, amax, J);
aa = ph.aa;
T1 = ph.T1;
T2 = ph.T2;
d  = [T1, T2, T1, T4, T1, T2, T1];       % 七段时长
T  = sum(d);

% ---------- 2. 逐段推进，算出每段起点的状态 ----------
s0 = zeros(1, 8);
v0 = zeros(1, 8);
for idx = 1:7
    [s_end, v_end] = phase_eval(idx, d(idx), s0(idx), v0(idx), aa, J);
    s0(idx + 1) = s_end;
    v0(idx + 1) = v_end;
end

% ---------- 3. 采样 ----------
t = (0:ts:T).';
if t(end) < T
    t = [t; T];                          %#ok<AGROW>
end

N  = numel(t);
tr.t = t;
tr.s = zeros(N, 1);
tr.v = zeros(N, 1);
tr.a = zeros(N, 1);
tr.j = zeros(N, 1);

cum = [0, cumsum(d)];
cum(end) = T;
for k = 1:N
    tk = min(t(k), T);
    idx = find(tk < cum(2:end), 1);
    if isempty(idx)
        idx = 7;
    end
    tau = tk - cum(idx);
    [sk, vk, ak, jk] = phase_eval(idx, tau, s0(idx), v0(idx), aa, J);
    tr.s(k) = sk;
    tr.v(k) = vk;
    tr.a(k) = ak;
    tr.j(k) = jk;
end

tr.T = T;
tr.T1 = T1; tr.T2 = T2; tr.T4 = T4;
tr.va = va;
tr.aa = aa;
tr.S  = S;
tr.d  = d;

end

% ======================================================================
function [Sacc, ph] = accel_dist(va, amax, J)
%ACCEL_DIST  从静止加速到 va 所走的距离（三段：加加速 / 匀加速 / 减加速）

if va <= 0
    ph = struct('aa', 0, 'T1', 0, 'T2', 0, 's1', 0, 'v1', 0, 's2', 0, 'v2', 0);
    Sacc = 0;
    return;
end

if va <= amax^2 / J
    ph.aa = sqrt(va * J);        % 用不满 amax，直接靠 J 加到这个速度
    ph.T1 = ph.aa / J;
    ph.T2 = 0;
else
    ph.aa = amax;
    ph.T1 = amax / J;
    ph.T2 = va / amax - ph.T1;
end

ph.s1 = J * ph.T1^3 / 6;
ph.v1 = 0.5 * J * ph.T1^2;
ph.s2 = ph.v1 * ph.T2 + 0.5 * ph.aa * ph.T2^2;
ph.v2 = ph.v1 + ph.aa * ph.T2;
ph.s3 = va * ph.T1 - ph.s1;

Sacc = ph.s1 + ph.s2 + ph.s3;

end

% ======================================================================
function [s_out, v_out, a_out, j_out] = phase_eval(idx, tau, s0, v0, aa, J)
%PHASE_EVAL  计算第 idx 段、段内时间 tau 处的位移/速度/加速度/加加速度

switch idx
    case 1
        j_out = J;
        a_out = J * tau;
        v_out = v0 + 0.5 * J * tau^2;
        s_out = s0 + v0 * tau + J * tau^3 / 6;
    case 2
        j_out = 0;
        a_out = aa;
        v_out = v0 + aa * tau;
        s_out = s0 + v0 * tau + 0.5 * aa * tau^2;
    case 3
        j_out = -J;
        a_out = aa - J * tau;
        v_out = v0 + aa * tau - 0.5 * J * tau^2;
        s_out = s0 + v0 * tau + 0.5 * aa * tau^2 - J * tau^3 / 6;
    case 4
        j_out = 0;
        a_out = 0;
        v_out = v0;
        s_out = s0 + v0 * tau;
    case 5
        j_out = -J;
        a_out = -J * tau;
        v_out = v0 - 0.5 * J * tau^2;
        s_out = s0 + v0 * tau - J * tau^3 / 6;
    case 6
        j_out = 0;
        a_out = -aa;
        v_out = v0 - aa * tau;
        s_out = s0 + v0 * tau - 0.5 * aa * tau^2;
    case 7
        j_out = J;
        a_out = -aa + J * tau;
        v_out = v0 - aa * tau + 0.5 * J * tau^2;
        s_out = s0 + v0 * tau - 0.5 * aa * tau^2 + J * tau^3 / 6;
    otherwise
        error('段号超出范围');
end

end
