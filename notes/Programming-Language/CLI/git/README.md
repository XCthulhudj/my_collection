# Git 常用命令速查

[← 返回笔记索引](../../../README.md)

整理自日常使用中遇到的几个问题：首次推送、分支重命名、提交说明、云端仓库改名后如何处理。

## 文件

| 文件 | 说明 |
|---|---|
| [Git常用命令速查.pdf](Git常用命令速查.pdf) | 成品，A4 两页，适合打印或手机查看 |
| [git-cheatsheet.html](git-cheatsheet.html) | 源文件，改样式或内容后重新生成 PDF |
| [Git命令(进阶).md](Git命令%28进阶%29.md) | 进阶笔记：状态标记、分支管理、远程仓库、Fetch/Pull/Push、Log/Show、Diff、Reset/Restore/Revert、Stash、Merge/Rebase、Cherry-pick、Tag、`.gitattributes` 文件属性与常用命令（含 `merge=ours` 保留当前分支版本示例）、git config 各级配置查看 |
| [修改中间本地提交方法.md](修改中间本地提交方法.md) | 用 `git rebase -i` 修改中间的未推送提交：`reword` 改说明、`edit` 改内容 / 删文件、冲突处理与备份 |

## 内容结构

1. 主线流程：工作区 → `add` → 暂存区 → `commit` → 本地仓库 → `push` → 远程仓库
2. 常用命令速查表（仓库、提交、分支、远程、回退对比）
3. `-u` / `-m` / `-M` / `commit -m` 参数辨析
4. 两种典型场景：本地项目首次上传、云端改名后改远程地址
5. 提交说明的常见写法
