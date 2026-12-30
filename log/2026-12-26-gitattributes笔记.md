# 2026-12-26 Git 进阶笔记补 .gitattributes

- 时间 / 会话：2026-12-26
- 目标：把 `.gitattributes` 使用的命令以表格形式加到 `notes/Programming-Language/CLI/git/Git命令(进阶).md`
- 状态：已完成
- 分支 / 环境：`main`；Windows

## 做了什么

| 文件 | 变更 | 原因 |
|---|---|---|
| `notes/Programming-Language/CLI/git/Git命令(进阶).md` | 在「常用指令」之前新增 `# **14. .gitattributes 文件属性**` 一节，包含两张表：常用命令（`git check-attr`、`git ls-files --eol`、`git add --renormalize`、`git config --get core.autocrlf`、`git diff --check` 等）和常用属性写法（`text=auto`、`eol=lf/crlf`、`binary`、LFS、`export-ignore`、`linguist-language`） | 按用户要求用表格记录 |
| `notes/Programming-Language/CLI/git/README.md` | 进阶笔记一行描述补上「`.gitattributes` 文件属性与常用命令」 | 目录索引同步 |

## 验证

| 检查项 | 命令 / 方法 | 结果 |
|---|---|---|
| 本地链接校验 | `build\scripts\check-links.ps1 -Quiet` | 通过（见任务报告） |
| 表格转义 | 检查插入的两张表 | 表内含管道的命令写成 `\|`，不会破坏列 |

## 关键决策与参数

- 新增为第 14 节，保留原有 1~13 节编号不变；`.gitattributes` 与第 12 节的 `.gitignore` 放一起对照看。
- 命令只写 Git 自带工具能验证的用法（`check-attr` / `ls-files --eol` / `add --renormalize`）。

## 遗留与下一步

- 相关文件：[Git命令(进阶).md](../notes/Programming-Language/CLI/git/Git命令%28进阶%29.md)