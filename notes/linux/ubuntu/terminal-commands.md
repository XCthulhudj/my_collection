# Ubuntu 终端命令

[← 返回笔记索引](../../README.md)

记录 Ubuntu 终端里常用的命令，目前先记 apt / dpkg 软件包管理。

## 1. 查看 apt 安装了什么应用

### 1.1 查看所有已安装的软件包

```bash
apt list --installed
```

### 1.2 只看软件包名称

```bash
dpkg -l
```

如果只想看名称：

```bash
dpkg-query -W -f='${binary:Package}\n'
```

### 1.3 查找指定软件

例如查找 GCC：

```bash
apt list --installed | grep gcc
```

或者：

```bash
dpkg -l | grep gcc
```

### 1.4 查看某个软件的详细信息

```bash
apt show gcc
```

### 1.5 查看 apt 安装历史

```bash
cat /var/log/apt/history.log
```

查看历史安装记录：

```bash
grep -E '^(Start-Date|Commandline|Install):' /var/log/apt/history.log
```

### 1.6 查看手动安装的软件

```bash
apt-mark showmanual
```

这个命令很有用，它可以区分：

- 手动安装的软件包；
- 作为依赖自动安装的软件包。

**推荐记住这三个命令：**

| 命令 | 用途 |
|---|---|
| `apt list --installed` | 查看已安装软件 |
| `apt-mark showmanual` | 查看手动安装软件 |
| `apt show 软件名` | 查看软件详细信息 |

## 2. dpkg 和 apt 的关系

`dpkg` 和 `apt` 都是 Debian/Ubuntu 的软件包管理工具，但它们处于不同层次。

**简单理解：APT 是上层的软件包管理工具，dpkg 是底层的软件包管理工具。**

### 2.1 两者的区别

| 对比 | dpkg | apt |
|---|---|---|
| 层级 | 底层 | 上层 |
| 主要作用 | 安装、卸载、管理 `.deb` 包 | 下载、安装、管理软件及依赖 |
| 自动处理依赖 | 不会自动解决 | 会自动解决 |
| 软件仓库 | 不直接管理 | 支持 |
| 常见命令 | `dpkg -i` | `apt install` |

### 2.2 两者的关系

```text
APT：软件仓库、依赖解析、下载、软件管理 → 调用底层安装工具
dpkg：实际处理 .deb 软件包的安装、卸载和配置
```

### 2.3 举个例子

使用 APT 安装 GCC：

```bash
sudo apt install gcc
```

APT 会：

1. 查询软件仓库；
2. 确定 GCC 需要哪些依赖；
3. 下载 GCC 和依赖包；
4. 调用 dpkg 安装软件包；
5. 完成软件配置。

如果直接使用 dpkg：

```bash
sudo dpkg -i gcc.deb
```

它会尝试安装本地的 `.deb` 文件，但如果缺少依赖，不会自动帮你下载并解决依赖。

### 2.4 常用命令对比

| 功能 | APT | dpkg |
|---|---|---|
| 安装 | `apt install gcc` | `dpkg -i gcc.deb` |
| 卸载 | `apt remove gcc` | `dpkg -r gcc` |
| 完全卸载 | `apt purge gcc` | `dpkg -P gcc` |
| 查询安装 | `apt list --installed` | `dpkg -l` |
| 查询详情 | `apt show gcc` | `dpkg -s gcc` |
| 查询文件归属 | `apt` 无直接对应常用命令 | `dpkg -S /path` |

**记忆方法：**

- `apt`：负责软件包的获取、依赖管理和整体管理；
- `dpkg`：负责 Debian 软件包的底层安装和管理。

## 相关

- [bash.md](../../Programming-Language/CLI/bash.md)：Linux Shell 常用命令速查
- [shortcuts.md](shortcuts.md)：Ubuntu 桌面快捷键（含终端快捷键）
