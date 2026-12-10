#### 0. 五次多项式

> ![trajectory0](./pictures/trajectory0.PNG) <br>

#### 1. 梯形速度（Trapezoidal Velocity Profile）

> ![trajectory2](./pictures/trajectory2.PNG) <br>
> ![trajectory3](./pictures/trajectory3.PNG) <br>
> 
> <div align="center"> Δt = t - t<sub>a</sub> - t<sub>c</sub> </div><br>

#### 2. S曲线（S-curve Acceleration）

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


#### 5. 多项式轨迹规划（Polynomial Trajectory Planning）

#### 6. 速度前瞻（Look-ahead Planning）


