# cmd / powershell / bash 常用命令对照表

| [cmd](#1) | [powershell](#2) | [bash](#3) |
| --- | --- | --- |

|[windows](#4) | [Ubuntu](#5) |
| --- | --- |

---

## 文件与文件夹

| 操作 | cmd | powershell | bash |
|---|---|---|---|
| 新建文件夹 | `mkdir test` | `mkdir test` | `mkdir test` |
| 新建空文件 | `type nul > a.txt` | `New-Item a.txt` | `touch a.txt` |
| 复制文件 | `copy a.txt b.txt` | `cp a.txt b.txt` | `cp a.txt b.txt` |
| 移动文件 | `move a.txt D:\test\` | `mv a.txt D:\test\` | `mv a.txt ~/test/` |
| 重命名 | `ren old.txt new.txt` | `ren old.txt new.txt` | `mv old.txt new.txt` |
| 删除文件 | `del a.txt` | `rm a.txt` | `rm a.txt` |
| 删除空文件夹 | `rmdir test` | `rmdir test` | `rmdir test` |
| 删除整个文件夹 | `rmdir /s /q test` | `rm -r -force test` | `rm -rf test` |

## 目录与查看

| 操作 | cmd | powershell | bash |
|---|---|---|---|
| 进入目录 | `cd test` | `cd test` | `cd test` |
| 返回上级目录 | `cd ..` | `cd ..` | `cd ..` |
| 回到主目录 | `cd %USERPROFILE%` | `cd ~` | `cd ~` |
| 查看当前路径 | `cd` | `pwd` | `pwd` |
| 列出目录内容 | `dir` | `ls` | `ls -l` |
| 查看文件内容 | `type a.txt` | `cat a.txt` | `cat a.txt` |
| 清屏 | `cls` | `cls` | `clear` |
| 输出文本 | `echo Hello` | `echo Hello` | `echo Hello` |

## 查找与文本处理

| 操作 | cmd | powershell | bash |
|---|---|---|---|
| 查找文件 | `where /r . a.txt` | `ls -Recurse -Filter a.txt` | `find . -name a.txt` |
| 搜索文件内容 | `findstr "xx" a.txt` | `sls "xx" a.txt` | `grep -n "xx" a.txt` |
| 统计行数 | `find /c /v "" a.txt` | `(cat a.txt).Count` | `wc -l a.txt` |

## 系统与网络

| 操作 | cmd | powershell | bash |
|---|---|---|---|
| 查看进程 | `tasklist` | `ps` | `ps aux` |
| 结束进程 | `taskkill /F /PID 1234` | `kill 1234` | `kill -9 1234` |
| 查看本机 IP | `ipconfig` | `ipconfig` | `ip a` |
| 测连通 | `ping 8.8.8.8` | `ping 8.8.8.8` | `ping 8.8.8.8` |
| 查看命令帮助 | `help` | `help <cmd>` | `man <cmd>` |

## 常用组合

| 操作 | cmd | powershell | bash |
|---|---|---|---|
| 查端口占用 | `netstat -ano \| findstr :80` | `netstat -ano \| findstr :80` | `ss -tlnp \| grep 80` |
| 查命令装在哪 | `where python` | `where.exe python` | `which python` |

---

# <a id="1">cmd</a>

<details>
<summary>通过.bat脚本运行程序：</summary>

> `start` 用来启动一个应用，使用方式：start 程序名 <br>
> `cmd /k` cmd后面的命令执行完后不关闭窗口 <br>
> `cmd /c` 执行完cmd命令后关闭窗口 <br>

```bat
start cmd /k "cd/d D:\AA\service\redis &&redis-server.exe redis.windows.conf &&taskkill /f /t /im cmd.exe"

start cmd /k "cd/d D:\AA\service\zookeeper-3.4.8\bin &&zkServer.cmd &&taskkill /f /t /im cmd.exe"

start cmd /c "cd/d D:\tmp\tomcat8\bin &&startup.bat"
```

> 打开vscode <br>

```bat
@echo off

start code "D:\Data\FPGA\co2_laser"

start code "D:\Data\FPGA\AI"

start code "D:\Data\Vscode\Demo_Project"

start code "D:\Data\Vscode\my_collection"

pause

exit
```

</details>

---

# <a id="2">powershell</a>

---

# <a id="3">bash</a>
<sup>[原文链接](https://www.cnblogs.com/linuxws/p/9307187.html)</sup>

---

# <a id="4">Windows</a>

## 环境变量

| 环境变量 | 对应目录 | 用途 |
| --- | --- | --- |
| `%APPDATA%`      | `AppData\Roaming`           | 用户漫游配置       |
| `%LocalAppData%` | `AppData\Local`             | 本地应用数据、缓存 |
| `%TEMP%`         | 通常为 `AppData\Local\Temp`  | 临时文件          |
| `%USERPROFILE%`  | `C:\Users\用户名`            | 用户主目录        |

---

# <a id="5">Ubuntu</a>