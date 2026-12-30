# 2026-12-26 Git 进阶笔记补 merge=ours 示例

- 时间 / 会话：2026-12-26
- 目标：把「`.gitattributes` 配合自定义合并驱动，合并时保留当前分支文件」的例子总结进 `Git命令(进阶).md`
- 状态：已完成
- 分支 / 环境：`main`；Windows

## 做了什么

| 文件 | 变更 | 原因 |
|---|---|---|
| `notes/Programming-Language/CLI/git/Git命令(进阶).md` | 第 14 节命令表新增 `git config merge.<名字>.driver <命令>` 一行；属性写法表后新增「例：合并时保留当前分支的版本（`merge=ours`）」：`.gitattributes` 写 `config.ini merge=ours`、`git config merge.ours.driver true`、dev/feature 对照表、两条注意（规则要提交、config 是本地/全局各配各的；只对正常三方合并有意义） | 用户要求把该例子总结进去 |
| `notes/Programming-Language/CLI/git/README.md` | 进阶笔记描述补「含 `merge=ours` 保留当前分支版本示例」 | 目录索引同步 |

## 验证

| 检查项 | 命令 / 方法 | 结果 |
|---|---|---|
| 本地链接校验 | `build\scripts\check-links.ps1 -Quiet` | 通过（见任务报告） |

## 关键决策与参数

- 例子按用户给的内容整理成表格 + 步骤，保留「`.gitattributes` 要提交、`merge.ours.driver` 默认只在当前仓库、不能理解成文件永不被改」三条关键提醒，并补充「只有双方都改动时才调用驱动」的边界。

## 遗留与下一步

- 相关文件：[Git命令(进阶).md](../notes/Programming-Language/CLI/git/Git命令%28进阶%29.md)
