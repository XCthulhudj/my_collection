# 2026-12-26 Git 进阶笔记补 git config 查看命令

- 时间 / 会话：2026-12-26
- 目标：把「只看特定级别的 git 配置（global / system / local）」的命令表加到 `Git命令(进阶).md`
- 状态：已完成
- 分支 / 环境：`main`；Windows

## 做了什么

| 文件 | 变更 | 原因 |
|---|---|---|
| `notes/Programming-Language/CLI/git/Git命令(进阶).md` | 新增「**15. git config 查看特定级别的配置**」：优先级说明；「只看某一层或某一项」表（`--local` / `--global` / `--system` / `--file` / `--get` / `--get-regexp`）；「看生效值和来源」表（`--list`、`--show-origin`、`--show-scope`、`--get`、`--get-all`） | 按用户要求把上面的回答写进笔记 |
| `notes/Programming-Language/CLI/git/README.md` | 进阶笔记描述补「git config 各级配置查看」 | 目录索引同步 |

## 验证

| 检查项 | 命令 / 方法 | 结果 |
|---|---|---|
| 本地链接校验 | `build\scripts\check-links.ps1 -Quiet` | 通过（见任务报告） |

## 关键决策与参数

- 新增为第 15 节，放在 `.gitattributes` 之后、「常用指令」之前；和前面第 14 节里的「配置级别」表内容一致。

## 遗留与下一步

- 相关文件：[Git命令(进阶).md](../notes/Programming-Language/CLI/git/Git命令%28进阶%29.md)
