#### 0. 五次多项式

> ![trajectory0](./pictures/trajectory0.PNG) <br>

#### 1. 梯形速度（Trapezoidal Velocity Profile）

> ![trajectory2](./pictures/trajectory2.PNG) <br>
> ![trajectory3](./pictures/trajectory3.PNG) <br>
> 
> <div align="center"> Δt = t - t<sub>a</sub> - t<sub>c</sub> </div><br>

#### 2. S曲线（S-curve Acceleration）

> 梯形：加速->匀速->减速 <br>
> S曲线：加加速（T<sub>1</sub>）->匀加速（T<sub>2</sub>）->减加速（T<sub>3</sub>）->匀速（T<sub>4</sub>）->加减速（T<sub>5</sub>）->匀减速（T<sub>6</sub>）->减减速（T<sub>7</sub>） <br>
> ![trajectory4](./pictures/trajectory4.png) <br>
> ![trajectory5](./pictures/trajectory5.jpg) <br>
> <br>
> **加速度与时间的关系函数（作为分段函数处理，可以引入tau变量作为相对某一时刻而言的时间）:** <br>
> <br>
> ![trajectory6](./pictures/trajectory6.PNG) <br>
> 上式中：J > 0，tau<sub>3</sub> = t - t<sub>2</sub> <br>
> <br>
> **确定整个运动过程，只需三个最基本的系统参数：**<br>
> - `最大速度` ***v<sub>max</sub>*** : 反映了系统的最大运行能力 <br>
> - `最大加速度` ***a<sub>max</sub>*** : 反映了系统的最大加减速能力 <br>
> - `加加速度` ***J*** : 反映了系统的柔性（柔性越大，过冲越大，运行时间越短） <br>

#### 3. 直线插补（Linear Interpolation）

计算运动过程每个时刻的目标坐标 <br>

> 起点：P<sub>0</sub>=(x<sub>0</sub>, y<sub>0</sub>) <br>
> 终点：P<sub>1</sub>=(x<sub>1</sub>, y<sub>1</sub>) <br>
> 
> 定义运动比例参数：s ∈ [0,1] <br>
> 则：<br>
> - x(s) = x<sub>0</sub> + s(x<sub>1</sub> - x<sub>0</sub>) <br>
> - y(s) = y<sub>0</sub> + s(y<sub>1</sub> - y<sub>0</sub>) <br>
>
> 当：<br>
> - s = 0:位于起点 <br>
> - s = 0.5:位于线段中点 <br>
> - s = 1:到达终点 <br>

加入时间参数 <br>

> 实际机械结构不能瞬间从静止达到目标速度，因此需要时间参数化 <br>
> `使用五次多项式`: <br>
> ![trajectory1](./pictures/trajectory1.PNG) <br>

#### 4. 圆弧插补（Circular Interpolation）

> ![trajectory7](./pictures/trajectory7.PNG) <br>
> ![trajectory8](./pictures/trajectory8.PNG) <br>

#### 5. 多项式轨迹规划（Polynomial Trajectory Planning）

五次多项式规划的位移方程：
```
s = c0 + c1 * t + c2 * t^2 + c3 * t^3 + c4 * t^4 + c5 * t^5
```

6个系数，需要六个方程联立求解，方程组可以通过以下6个条件得到：
```
s(0) = 0 %起始位移为零
s(T) = s %终点位移为s
v(0) = 0 %起始速度为零（零速启动）
v(T) = 0 %终点速度为零（零速停止）
a(0) = 0 %起始加速度为零（零加速度启动，柔顺、冲击小）
a(T) = 0 %终点加速度为零（零加速度停止，柔顺、冲击小）
```

同时需要计算未知数`T`，即**运动时间**：

> 1. 计算速度最大值（始末时刻及速度导数等于零的时刻），得到位移、运动时间T_v和速度最大值的关系； <br>

> 2. 计算加速度最大值（始末时刻及加速度导数等于零的时刻），得到位移、运动时间T_a和加速度最大值的关系； <br>

> 3. 计算跃度最大值（始末时刻及跃度导数等于零的时刻），得到位移、运动时间T_j和跃度最大值的关系。 <br>

对于某一款机器人，都有其运动性能参数，如最大速度v_max、最大加速度a_max和最大跃度j_max。分别假设运动过程中达到了最大速度、最大加速度和最大跃度，可以得到三种时间，公式如下：
```
T_v = 15 * s / (8 * v_max); 
T_a = sqrt(10 * s / (sqrt(3) * a_max)); 
T_j = (60 * s / j_max) ^ (1/3);
```

此时再去解方程组，即可得到多项式系数，完成5次多项式规划的创建，更新时只需将时间t代入位移方程即可得到每个时刻的位移。

#### 6. 速度前瞻（Look-ahead Planning）

> ![trajectory9](./pictures/trajectory9.PNG) <br>
> ![trajectory10](./pictures/trajectory10.PNG) <br>
> ![trajectory11](./pictures/trajectory11.PNG) <br>
> ![trajectory12](./pictures/trajectory12.PNG) <br>
