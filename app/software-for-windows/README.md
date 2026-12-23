# Windows 应用软件

[← 返回软件安装记录](../README.md)

记录 Windows 下的桌面应用软件（目前有 KiCad）。新的软件直接往下加一节，格式参照 KiCad。

## KiCad

**干什么用：** 免费开源的 PCB 设计软件（GPLv3），原理图 + PCB + 符号/封装库 + 3D 预览 + SPICE 集成在一起。适合 STM32 / 嵌入式开发板、开源硬件、个人和小批量打样。

- 工程文件是**文本格式**（`.kicad_sch` / `.kicad_pcb`），可以用 Git 管理看 diff；
- 自带 `kicad-cli`，能命令行批量导出 Gerber / STEP / BOM、跑 DRC，方便接脚本；
- 国内可以用 **华秋 KiCad 发行版**（下载快），配合嘉立创插件一键出生产文件、下打样单。

**选哪个版本：**

- 装 **10.x 稳定版**（2026 年 3 月发布 10.0，当前主线）；
- 9.x 仍可用，老项目不急着升；
- **11.0 目前只有 RC**，不建议当主力；
- 国内下载慢就用 [华秋 KiCad 发行版](https://kicad.eda.cn/docs/posts/KiCad-10.0.5-Release.html)（基于官方、下载快）。

**安装（Windows）：**

1. 官网 <https://www.kicad.org/download/> 下 Windows 64 位安装包；
2. 安装时保持勾选**安装符号库 / 封装库**（体积大，但省得以后自己配）；
3. 装完在 `Plugin and Content Manager` 里装**嘉立创 KiCad 插件**，用于导出 Gerber / BOM、跳转打样下单；
4. 需要中文界面：`Preferences → Language → 简体中文`（部分版本需重启）。

**验证：**

```powershell
kicad-cli --version                 # 命令行可用（若不在 PATH，去安装目录 bin 下找）
```

```text
打开 KiCad → 新建工程 → 原理图放一个元件 → 更新 PCB → 能正常跑起来就 OK
```

**注意：**

- 官方库很大，装完 C 盘会占几个 GB，仓促装完记得确认库目录在 `Preferences → Configure Paths` 里都是对的；
- 跟公司里跑 Altium 的项目协同时，KiCad 不能直接替代 AD；工程统一用什么就随什么；
- 只是做简单两层板、想最快下单，立创 EDA 上手更快；要做复杂点的多层板、想用 Git 管工程，KiCad 更合适；
- 打样前一定跑一次 DRC，特别是线宽、间距、过孔、孤立焊盘这几项。
