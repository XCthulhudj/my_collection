# 网站收藏

按用途分 9 类，全部收在这一个文件里。新增网站直接加到对应分类的表格中。

## 快速索引

| 分类 | 收录内容 |
|---|---|
| [硬件与 PCB](#硬件与-pcb) | 开源硬件项目、原理图 / PCB、电源与器件、KiCad / EDA |
| [机械与三维](#机械与三维) | CAD 模型库、机械零件与装配体 |
| [嵌入式与构建工具](#嵌入式与构建工具) | RT-Thread / QEMU 开发、Makefile、SCons 等构建工具 |
| [控制与机器人](#控制与机器人) | 倒立摆、轨迹规划、路径规划、运动控制 |
| [Linux 与 WSL](#linux-与-wsl) | Ubuntu 入门与安装、换源、WSL2 安装与迁移、Python 多环境管理（pyenv） |
| [软件与工具资源](#软件与工具资源) | 软件资源站、部署平台、第三方服务 |
| [代码托管与协作](#代码托管与协作) | GitHub、Gitee 等 Git 托管与协作平台 |
| [AI 助手](#ai-助手) | 对话式 AI、代码辅助 |
| [技术学习与社区](#技术学习与社区) | 技术博客、博客园、教程与问答 |

## 硬件与 PCB

> 开源硬件项目、原理图与 PCB 设计、电源与器件选型、KiCad / EDA 文档与下载。

| 名称 | 链接 | 用途 |
|---|---|---|
| 立创开源硬件平台（OSHWHub） | <https://oshwhub.com/> | 查找和分享开源电子项目，可参考硬件设计、原理图、PCB、嵌入式程序及项目实现方案。适合电子设计、单片机和嵌入式开发学习。 |
| f427-heluo ·「河洛」双核开发板（STM32F427VIT6） | <https://github.com/lsl-sys/f427-heluo> | 自研 STM32F427VIT6 双核开发板参考工程：含三个 STM32 固件工程、PC 端 Python 工具和完整工程文档，涉及电机控制 / 飞控实时控制、FreeRTOS OTA 升级、板载无线 DAPlink。适合 STM32F427 硬件与固件设计参考。 |
| PCB 电源设计（CSDN） | <https://blog.csdn.net/weixin_45365488/article/details/134033683> | PCB 电源部分的设计思路与布局要点教程，可作为电源电路布局布线参考。 |
| MOS 管详解（CSDN） | <https://blog.csdn.net/qq_51272949/article/details/139710213> | NMOS / PMOS 工作原理、体二极管、选型关键参数（Vds、Vgs(th)、Id、gm、Rds(on)、开关速度）以及导通 / 开关损耗分析，偏工程选型与驱动设计。 |
| KiCad 官方文档（中 / 英） | <https://docs.kicad.org/> | 开源 EDA 的官方手册：入门教程、原理图 / PCB 设计、符号与封装库、`kicad-cli` 命令行、Python 脚本接口。按版本分 9.0 / 10.0 等目录，也有简体中文。 |
| 华秋 KiCad 发行版 | <https://kicad.eda.cn/> | 基于官方的 KiCad 国内发行版，下载源在国内（速度快），版本说明见站点里的发布页；配套嘉立创插件方便出 Gerber / BOM 和打样下单。 |

## 机械与三维

> CAD 三维模型库、机械零件与装配体、结构设计建模参考。

| 名称 | 链接 | 用途 |
|---|---|---|
| GrabCAD Library | <https://grabcad.com/library?page=1&time=all_time&sort=recent> | CAD 三维模型资源库，可搜索和参考机械零件、装配体及设备模型，适合机械结构设计和建模参考。 |

## 嵌入式与构建工具

> RT-Thread / QEMU / VS Code 开发，以及 Makefile、SCons 等构建工具的使用教程。

| 名称 | 链接 | 用途 |
|---|---|---|
| Makefile 学习笔记（博客园 · 凌杰） | <https://www.cnblogs.com/owlman/p/5514724.html> | 以 K&R 的 calc 程序为例，从最简规则逐步推到变量、模式规则、自动变量（`$<`/`$@`）、`.PHONY` 伪目标和 `wildcard`/`shell` 函数，并整理了 Tab 缩进、`-j` 并发、`=` 与 `:=` 等常见陷阱。 |
| SCons 使用教程（博客园 · dreamboy2000） | <https://www.cnblogs.com/dreamboy2000/p/15355410.html> | SCons 构建工具入门：`SConstruct` 写法（本质是 Python 脚本）、`Program`/`Object`/`Library`/`SharedLibrary` 编译方法、`Glob`/`Split` 批量收源文件、`CPPPATH` 隐式依赖、`Environment`/`Clone` 多套编译环境与 `SConscript` 子目录组织。适合作为 Makefile 的替代方案参考。 |
| 使用 VS Code 开发 RT-Thread（RT-Thread 官方文档 · AN0021） | <https://www.rt-thread.org/document/site/#/rt-thread-version/rt-thread-standard/application-note/setup/qemu/vscode/an0021-qemu-vscode> | RT-Thread 应用笔记 AN0021：用 QEMU 跑 RT-Thread 并配 VS Code 开发环境（工程配置、编译、调试），没有开发板也能把 RTOS 跑起来。和 NextPilot 的 `bsps/sitl/qemu` 是同一套思路，可对照看。 |

## 控制与机器人

> 倒立摆建模、运动控制 / 轨迹规划、路径规划算法。

| 名称 | 链接 | 用途 |
|---|---|---|
| 【玩转倒立摆】（一）数学模型的建立（CSDN · C.Yang_） | <https://blog.csdn.net/ych0872/article/details/150410107> | 一阶倒立摆建模教程：用牛顿力学推物理方程（小车 + 摆杆、阻尼、相互作用力）→ 状态空间模型 → 在平衡点附近泰勒展开线性化，给出线性状态空间形式。适合平衡车、电机闭环控制入门，配套 MATLAB 仿真。 |
| S 形速度曲线规划（CSDN · 小麦大叔） | <https://blog.csdn.net/u010632165/article/details/104951091> | 运动控制里的加减速规划：7 段 S 曲线（加加速 / 匀加速 / 减加速 / 匀速 / 加减速 / 匀减速 / 减减速）、引入加加速度 J、与 T 形曲线的对比、加速度 / 速度 / 位移方程推导，附 MATLAB 与 C 语言实现。适合伺服 / 步进电机轨迹规划、抑制启停冲击。 |
| 路径规划算法学习路线（CSDN · gitblog_00508） | <https://blog.csdn.net/gitblog_00508/article/details/160248799> | 机器人路径规划入门路线：A\* / Dijkstra / D\* Lite / RRT / RRT\* / BFS·DFS 按场景选型、复杂度与路径质量对比、四步学习计划，并以开源的 PathPlanning 项目（30+ 算法带动画演示）为主线讲模块结构与示例代码。**注意**：原文声明部分内容由 AI 辅助生成，具体实现以项目源码为准。 |

## Linux 与 WSL

> Ubuntu 入门与安装软件、更换国内镜像源，WSL2 安装与目录迁移，Python 多环境管理（pyenv）。

| 名称 | 链接 | 用途 |
|---|---|---|
| Ubuntu 完全教程（博客园 · dutlei） | <https://www.cnblogs.com/dutlei/archive/2012/11/20/2778327.html> | Ubuntu / Linux 入门长文：基本操作、分区与安装、命令行语法、文件操作、权限（chmod/chown/SUID）、压缩解压、搜索（find/grep）、用户管理等，可当速查手册用。 |
| Ubuntu 更换国内镜像源（CSDN · 番茄牛肉~） | <https://blog.csdn.net/weixin_42419823/article/details/137748486> | 换源实操：备份 `/etc/apt/sources.list` → `sed` 批量替换或手动写入阿里 / 清华 / 中科大 / 网易源 → `apt update && upgrade`。附带各版本代号（noble / jammy / focal / bionic）和 vim 无权限保存的 `:w !sudo tee %` 技巧。 |
| 【Ubuntu 20.04】如何安装软件（CSDN · 猫巳） | <https://blog.csdn.net/qq_31635851/article/details/123895109> | 装软件的五种方式：软件商店、`apt`（含 apt 与 apt-get 对照表、`apt -f install` 修复损坏包）、`snap`、`dpkg -i` 装 deb 包、源码 `./configure && make && sudo make install`。换源之后按这篇装软件最顺手。 |
| WSL2 安装教程（知乎专栏） | <https://zhuanlan.zhihu.com/p/475021546> | Windows 上装 WSL2：开启 WSL 与虚拟机平台（`dism`/`启用或关闭 Windows 功能`）、安装 WSL2 内核更新、用 `wsl --set-default-version 2` 切到 WSL2、装 Linux 发行版并配置，常见报错（虚拟化未开、0x80370102 等）的处理。 |
| Windows 终极开发环境：WSL2 从零到一实战指南（知乎 · 香生享IT） | <https://zhuanlan.zhihu.com/p/1961718875029758545> | WSL2 入门到实战：概念与轻量级 Hyper-V 原理、Windows 11 下 `wsl --install` 一键安装、`\\wsl$` 与 `/mnt/` 文件互通、VS Code Remote - WSL 开发、localhost 端口转发，以及 `wsl --update` / `--shutdown` / `--status` 日常维护。 |
| WSL 修改默认安装目录到其他盘（博客园 · 闲云-野鹤） | <https://www.cnblogs.com/tl542475736/p/14855863.html> | 把 WSL 发行版从系统盘迁到其他盘：`wsl -l --all -v` 查分发版 → `wsl --export` 导出为 tar 备份 → `wsl --unregister` 注销 → `wsl --import` 重新导入到目标目录（如 `D:\wsl-ubuntu20.04`）→ `ubuntu2004 config --default-user` 恢复默认登录用户。注意 `--unregister` 会注销原分发版，操作前务必备份。 |
| Python 多环境管理神器 pyenv（博客园 · doublexi） | <https://www.cnblogs.com/doublexi/p/15786911.html> | Python 多版本解释器与环境管理教程：pyenv 通过把目标解释器路径插到 `PATH` 最前面来切换版本；介绍 git clone / 安装脚本两种安装方式、`pyenv install` 安装指定版本、`pyenv versions` 查看版本、pyenv-virtualenv 管理虚拟环境，并与 venv / virtualenv 做对比。注意：pyenv 不支持 Windows，Windows 可用 pyenv-win 替代。 |

## 软件与工具资源

> 软件资源整理站、部署平台、第三方服务。

| 名称 | 链接 | 用途 |
|---|---|---|
| 石头干货箱（QQStone） | <https://qqstone.top/> | 软件与技术资源整理网站，包含 Windows 常用软件、科研工具、开发编程工具以及部分使用教程。下载软件时建议核对软件来源、版本和授权信息，优先选择软件官方渠道。 |
| Netlify（团队 xcthulhudj 的 Projects 控制台） | <https://app.netlify.com/teams/xcthulhudj/projects> | Web 应用 / 静态网站托管与部署平台：连接 Git 仓库后推送即可自动构建部署，支持 Deploy Previews、CDN、Serverless / Edge Functions 等。当前链接为团队 xcthulhudj 的 Projects 列表，需登录 Netlify 账号。 |
| 链动小铺 · 美实卡 codex 验证码（短效接码） | <https://wzyp.cn/item/kyp8m9> | 自动发卡平台（链动小铺 ldxp.cn）的商品页：美实卡 codex 验证码、短效接码服务，约 ¥3.2，拍下自动发卡。**注意**：第三方平台，页面写明售后标准严格（风控/连带号码不售后）；接码涉及第三方账号注册，注意合规与账号安全风险。 |

## 代码托管与协作

> Git 代码托管平台、开源项目查找、Issue / Pull Request 协作。

| 名称 | 链接 | 用途 |
|---|---|---|
| GitHub | <https://github.com/login?return_to=%2Fdashboard> | 代码托管与开源协作平台，可查找开源项目、阅读源码、管理个人仓库、提交 Issue 和 Pull Request。当前链接为登录入口。 |
| Gitee（码云） | <https://gitee.com/> | 基于 Git 的代码托管和研发协作平台，可创建仓库、管理代码版本、提交变更及协作开发，国内访问和使用较方便。 |

相关笔记：[Git 常用命令速查](notes/Programming-Language/CLI/git/README.md)

## AI 助手

> 对话式 AI 工具，用于技术问答、代码辅助、文档撰写与资料整理。

| 名称 | 链接 | 用途 |
|---|---|---|
| DeepSeek | <https://chat.deepseek.com/> | AI 对话助手，可用于技术问答、代码辅助、资料整理和思路分析。 |
| ChatGPT | <https://chatgpt.com/> | AI 助手，可用于技术学习、代码编写与调试、文档撰写、方案分析和资料总结。 |

## 技术学习与社区

> 技术博客、编程教程、问答社区、问题排查与经验分享。

| 名称 | 链接 | 用途 |
|---|---|---|
| CSDN | <https://www.csdn.net/> | 开发者技术社区，包含技术博客、编程教程、开发问答、资源下载和学习内容，可用于查找开发问题的解决思路。 |
| 博客园（cnblogs） | <https://www.cnblogs.com/> | 老牌中文技术博客社区，原创文章较多，偏实战与原理分析，涉及 .NET、Java、前端、数据库、运维等方向。适合查找具体技术点的深入文章和踩坑记录。 |

---

记录约定：名称、链接、用途写清楚，用途写具体一点，方便日后回忆为什么收藏；软件下载类网站注明来源与授权风险，优先从官网获取。
