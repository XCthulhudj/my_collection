# pip 镜像源

[← 返回笔记索引](../../../README.md)

pip 默认从 PyPI 官方源（pypi.org）下载，国内直连经常很慢或超时；换成国内镜像源能明显提速。

## 常用镜像源

| 镜像 | 地址 |
|---|---|
| 清华大学（TUNA） | <https://pypi.tuna.tsinghua.edu.cn/simple/> |
| 阿里云 | <https://mirrors.aliyun.com/pypi/simple/> |
| 中国科学技术大学（USTC） | <https://pypi.mirrors.ustc.edu.cn/simple/> |
| 华为云 | <https://repo.huaweicloud.com/repository/pypi/simple/> |
| 腾讯云 | <https://mirrors.cloud.tencent.com/pypi/simple/> |

## 临时使用（只对这条命令生效）

```powershell
pip install <安装包> -i <镜像源>
```

`-i` 是 `--index-url` 的缩写。例如用清华源装 numpy：

```powershell
pip install numpy -i https://pypi.tuna.tsinghua.edu.cn/simple/
```

用项目虚拟环境时，前面换成 venv 里的 pip 或 `python -m pip`：

```powershell
.\.venv\Scripts\python.exe -m pip install numpy -i https://pypi.tuna.tsinghua.edu.cn/simple/
```

装 `requirements.txt` 也可以一次带上镜像源：

```powershell
pip install -r requirements.txt -i https://pypi.tuna.tsinghua.edu.cn/simple/
```

## 永久配置（推荐，以后不用每次加 `-i`）

```powershell
# 设置
pip config set global.index-url https://pypi.tuna.tsinghua.edu.cn/simple/

# 查看当前配置
pip config list

# 恢复官方源
pip config unset global.index-url
```

也可以手动写配置文件：

| 系统 | 路径 |
|---|---|
| Windows | `%APPDATA%\pip\pip.ini` |
| Linux / macOS | `~/.pip/pip.conf` 或 `~/.config/pip/pip.conf` |

```ini
[global]
index-url = https://pypi.tuna.tsinghua.edu.cn/simple/
```

> 只想给某个虚拟环境单独配置时，在激活该环境后执行 `pip config set --site global.index-url ...`，会写到该环境里的配置文件，不影响其他环境。

## 注意

- 镜像同步可能有延迟：某个包刚发新版本时，国内源有时还搜不到，可临时用官方源 `-i https://pypi.org/simple` 或稍等重试。
- 如果遇到 SSL 证书校验错误（常见于旧系统 / 自签证书环境），可以临时加 `--trusted-host <镜像域名>` 绕过；不建议长期关闭校验。
- 换了源结果装到的包有问题（千奇百怪的版本冲突）时，先看是不是镜像站同步的时间差，再排查依赖。
