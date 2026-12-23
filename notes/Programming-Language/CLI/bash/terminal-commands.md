# Ubuntu 终端命令

[← 返回笔记索引](../../../README.md)

记录 Ubuntu 终端里常用的命令，目前先记 apt / dpkg 软件包管理。查命令直接看表格左列。

## 1. 查看 apt 安装了什么应用

| 目的 | 命令 | 说明 |
|---|---|---|
| 查看所有已安装的软件包 | `apt list --installed` | 列出系统里已安装的包 |
| 查看已安装的软件包（底层） | `dpkg -l` | 每行一个包，带版本、架构、描述 |
| 只看软件包名称 | `dpkg-query -W -f='${binary:Package}\n'` | 只输出包名，方便管道处理 |
| 查找指定软件 | `apt list --installed \| grep gcc` | 以查找 GCC 为例 |
| 查找指定软件（底层） | `dpkg -l \| grep gcc` | 同上，改用 dpkg 列表 |
| 查看某个软件的详细信息 | `apt show gcc` | 显示版本、依赖、来源等 |
| 查看 apt 安装历史 | `cat /var/log/apt/history.log` | 完整安装 / 卸载日志 |
| 只看历史安装记录 | `grep -E '^(Start-Date\|Commandline\|Install):' /var/log/apt/history.log` | 只保留时间、命令、安装项 |
| 查看手动安装的软件 | `apt-mark showmanual` | 区分手动安装与作为依赖自动安装的包 |

**推荐记住这三个：**

| 命令 | 用途 |
|---|---|
| `apt list --installed` | 查看已安装软件 |
| `apt-mark showmanual` | 查看手动安装软件 |
| `apt show 软件名` | 查看软件详细信息 |

## 2. dpkg 和 apt 的关系

`dpkg` 和 `apt` 都是 Debian/Ubuntu 的软件包管理工具，但处于不同层次：**APT 是上层，dpkg 是底层。**

| 对比 | dpkg | apt |
|---|---|---|
| 层级 | 底层 | 上层 |
| 主要作用 | 安装、卸载、管理 `.deb` 包 | 下载、安装、管理软件及依赖 |
| 自动处理依赖 | 不会自动解决 | 会自动解决 |
| 软件仓库 | 不直接管理 | 支持 |
| 常见命令 | `dpkg -i` | `apt install` |

| 层 | 职责 |
|---|---|
| APT（上层） | 软件仓库、依赖解析、下载、软件管理，然后调用底层安装工具 |
| dpkg（底层） | 实际处理 `.deb` 软件包的安装、卸载和配置 |

### 举个例子

| 命令 | 行为 |
|---|---|
| `sudo apt install gcc` | 查软件仓库 → 确定依赖 → 下载包 → 调用 dpkg 安装 → 完成配置 |
| `sudo dpkg -i gcc.deb` | 只装本地 `.deb`；缺依赖不会自动下载解决 |

### 常用命令对比

| 功能 | APT | dpkg |
|---|---|---|
| 安装 | `apt install gcc` | `dpkg -i gcc.deb` |
| 卸载 | `apt remove gcc` | `dpkg -r gcc` |
| 完全卸载 | `apt purge gcc` | `dpkg -P gcc` |
| 查询安装 | `apt list --installed` | `dpkg -l` |
| 查询详情 | `apt show gcc` | `dpkg -s gcc` |
| 查询文件归属 | `apt` 无直接对应常用命令 | `dpkg -S /path` |

**记忆方法：**

| 工具 | 负责 |
|---|---|
| `apt` | 软件包的获取、依赖管理和整体管理 |
| `dpkg` | Debian 软件包的底层安装和管理 |

## 相关

- [bash.md](bash.md)：Linux Shell 常用命令速查
- [Ubuntu 桌面快捷键](../../../Shortcut-Key/linux/ubuntu/README.md)：Ubuntu 快捷键（含终端快捷键）
