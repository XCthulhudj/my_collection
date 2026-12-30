# <div align="center"><a id="0"> Git </a></div>

> 常见 Git 状态标记：
> 
> | 标记  | 含义                    |
> | --- | --------------------- |
> | `U` | Untracked，未跟踪         |
> | `M` | Modified，已修改          |
> | `A` | Added，新增并已暂存          |
> | `D` | Deleted，已删除           |
> | `R` | Renamed，已重命名          |
> | `S` | Staged，已暂存（部分界面或扩展使用） |
>
> 术语: 
>
> | 英文            | 中文    | 含义               |
> | ------------- | ----- | ---------------- |
> | HEAD          | 头指针   | 指向当前检出的提交        |
> | Upstream      | 上游分支  | 当前分支跟踪的远程分支      |
> | Detached HEAD | 分离头指针 | HEAD 直接指向提交而不是分支 |
> | Fast-forward  | 快进合并  | 不产生额外合并提交的合并     |
> | Conflict      | 冲突    | 不同修改无法自动合并       |
> | Working Tree  | 工作树   | 当前检出的文件目录        |

Git 目录索引

- [1. 分支管理（Branch）](#1-分支管理branch)
- [2. 远程仓库管理（Remote）](#2-远程仓库管理remote)
- [3. 拉取与推送（Fetch / Pull / Push）](#3-拉取与推送fetch--pull--push)
- [4. 查看提交记录（Log / Show）](#4-查看提交记录log--show)
- [5. 查看文件差异（Diff）](#5-查看文件差异diff)
- [6. 撤销与回退（Reset / Restore / Revert）](#6-撤销与回退reset--restore--revert)
- [7. 暂存工作现场（Stash）](#7-暂存工作现场stash)
- [8. 分支合并与变基（Merge / Rebase）](#8-分支合并与变基merge--rebase)
- [9. 挑选提交（Cherry-pick）](#9-挑选提交cherry-pick)
- [10. 标签管理（Tag）](#10-标签管理tag)
- [11. 子模块管理（Submodule）](#11-子模块管理submodule)
- [12. 清理与忽略文件](#12-清理与忽略文件)
- [13. 高级排查命令](#13-高级排查命令)
- [Git 官方文档](https://git-scm.com/docs)
- [常用指令](#常用指令)

---

# **1. 分支管理（Branch）**

| 命令                      | 作用        |
| ----------------------- | --------- |
| `git branch`            | 查看本地分支    |
| `git branch -a`         | 查看所有分支    |
| `git branch -r`         | 查看远程分支    |
| `git branch -v`         | 查看分支及最新提交 |
| `git branch dev`        | 创建 dev 分支 |
| `git switch dev`        | 切换分支      |
| `git switch -c dev`     | 创建并切换分支   |
| `git branch -d dev`     | 删除已合并分支   |
| `git branch -D dev`     | 强制删除分支    |
| `git branch -m old new` | 重命名分支     |

**注意：** `switch` 是较新的分支切换命令，推荐替代传统的 `checkout`。

# **2. 远程仓库管理（Remote）**

| 命令                                | 作用          |
| --------------------------------- | ----------- |
| `git remote -v`                   | 查看所有远程仓库    |
| `git remote add origin URL`       | 添加远程仓库      |
| `git remote remove origin`        | 删除远程仓库关联    |
| `git remote rename origin github` | 重命名远程仓库     |
| `git remote set-url origin URL`   | 修改远程仓库地址    |
| `git remote show origin`          | 查看远程仓库详细信息  |
| `git ls-remote origin`            | 查看远程仓库引用    |

> `origin`是自定义远程仓库名称 <br>

# **3. 拉取与推送（Fetch / Pull / Push）**

| 命令                             | 作用              |
| ------------------------------ | --------------- |
| `git fetch`                    | 获取远程更新，不修改当前分支  |
| `git fetch --all`              | 获取所有远程仓库更新      |
| `git pull`                     | 拉取并整合远程更新       |
| `git pull --rebase`            | 拉取并通过 rebase 整合 |
| `git push`                     | 推送当前分支          |
| `git push -u origin dev`       | 推送并建立上游关联       |
| `git push origin --delete dev` | 删除远程 dev 分支     |
| `git push --force-with-lease`  | 安全性更高的强制推送      |

特别理解：

- `fetch`：只下载远程提交信息。
- `pull`：相当于 `fetch` + `merge`（默认配置下）。
- `push`：将本地提交上传到远程仓库。

# **4. 查看提交记录（Log / Show）**

| 命令                                | 作用          |
| --------------------------------- | ----------- |
| `git log`                         | 查看提交历史      |
| `git log --oneline`               | 单行显示提交记录    |
| `git log --graph`                 | 图形化显示分支历史   |
| `git log --oneline --graph --all` | 查看所有分支提交图   |
| `git log -n 5`                    | 查看最近 5 次提交  |
| `git log --author="张三"`           | 按作者筛选       |
| `git log --since="2026-01-01"`    | 按时间筛选       |
| `git show`                        | 查看最近一次提交详情  |
| `git show <commit>`               | 查看指定提交详情    |
| `git show --stat`                 | 查看提交修改了哪些文件 |

推荐记住：

```
git log --oneline --graph --all
```

这个命令非常适合观察分支合并关系。

# **5. 查看文件差异（Diff）**

| 命令                     | 作用         |
| ---------------------- | ---------- |
| `git diff`             | 工作区与暂存区比较  |
| `git diff --cached`    | 暂存区与最近提交比较 |
| `git diff HEAD`        | 工作区与最近提交比较 |
| `git diff A B`         | 比较两个提交     |
| `git diff --name-only` | 只显示修改文件名   |
| `git diff --stat`      | 显示修改统计     |
| `git diff --word-diff` | 按单词显示差异    |

        ┌──────────────────────────────┐
        │          工作区              │
        │     Working Directory        │
        │                              │
        │        正在编辑的文件         │
        └──────────────────────────────┘
                    │
                    │ git add
                    ▼
        ┌──────────────────────────────┐
        │          暂存区              │
        │       Staging Area           │
        │                              │
        │        准备提交的文件         │
        └──────────────────────────────┘
                    │
                    │ git commit
                    ▼
        ┌──────────────────────────────┐
        │         本地仓库              │
        │        Repository            │
        │                              │
        │         已提交的版本          │
        └──────────────────────────────┘

# **6. 撤销与回退（Reset / Restore / Revert）**

注意：`reset`是 ***移动分支指针***

| 命令                          | 作用               |
| --------------------------- | ---------------- |
| `git restore file`          | 丢弃工作区文件修改        |
| `git restore --staged file` | 将文件移出暂存区         |
| `git reset --soft HEAD~1`   | 撤销最近一次提交，保留暂存区   |
| `git reset --mixed HEAD~1`  | 撤销最近一次提交，保留工作区修改 |
| `git reset --hard HEAD~1`   | 撤销最近一次提交及其修改     |
| `git revert <commit>`       | 新建一次反向提交，撤销指定提交  |
| `git commit --amend`        | 修改最近一次提交         |

### **reset 三种模式的区别**

假设最近一次提交是错误的：

| 模式        | 提交记录 | 暂存区    | 工作区  |
| --------- | ---- | ------ | ---- |
| `--soft`  | 回退   | 保留修改   | 保留修改 |
| `--mixed` | 回退   | 清空对应暂存 | 保留修改 |
| `--hard`  | 回退   | 回退     | 回退   |

**重点：**

- `reset`：移动当前分支指针，可能重写提交历史。
- `revert`：不删除旧提交，而是新增一个反向提交。

多人协作、已经推送的提交，通常优先考虑 `revert`。

# **7. 暂存工作现场（Stash）**

当你正在开发一个功能，突然需要切换分支修复 Bug，但又不想提交当前未完成的代码，就用 stash。

| 命令                       | 作用           |
| ------------------------ | ------------ |
| `git stash`              | 暂存当前修改       |
| `git stash push -m "描述"` | 暂存并添加说明      |
| `git stash list`         | 查看暂存列表       |
| `git stash show`         | 查看最近暂存内容     |
| `git stash show -p`      | 查看详细差异       |
| `git stash apply`        | 恢复最近暂存，不删除记录 |
| `git stash pop`          | 恢复并删除最近暂存记录  |
| `git stash drop`         | 删除最近暂存       |
| `git stash clear`        | 清空全部暂存       |

示例：

```
git stash push -m "RT-Thread BSP开发未完成"

git switch dev

# 修复完 Bug 后
git switch feature

git stash pop
```

注意：默认 stash 主要保存已跟踪文件的修改；需要连未跟踪文件一起保存，可以使用：

```
git stash -u
```

# **8. 分支合并与变基（Merge / Rebase）**

| 命令                      | 作用            |
| ----------------------- | ------------- |
| `git merge dev`         | 将 dev 合并到当前分支 |
| `git merge --no-ff dev` | 强制创建合并提交      |
| `git merge --abort`     | 取消正在进行的合并     |
| `git rebase dev`        | 将当前分支变基到 dev  |
| `git rebase -i HEAD~3`  | 交互式修改最近 3 次提交 |
| `git rebase --continue` | 解决冲突后继续变基     |
| `git rebase --abort`    | 取消变基          |

### **Merge 和 Rebase 的区别**

**Merge：保留分支合并历史**

```
A---B---C-------M
     \         /
      D---E---
```

合并提交 M 记录了两条开发路线的汇合。

**Rebase：将提交重新排列到新基底上**

```
A---B---C---D'---E'
```

D、E 被重新应用，形成新的提交 D'、E'。

我的建议：

- 公共开发分支：优先使用 merge。
- 自己的功能分支：可以使用 rebase 整理提交。
- 不要随意 rebase 已经被其他人使用的公共分支。

# **9. 挑选提交（Cherry-pick）**

有时你只想把某个分支中的一个提交拿到当前分支，而不是整个分支都合并。

```
git cherry-pick <commit>
```

例如：

```
master: A---B---C---D
              \
dev:           E---F
```

如果只想把 E 拿到 master：

```
git switch master
git cherry-pick <E的commit>
```

结果：

```
master: A---B---C---D---E'
              \
dev:           E---F
```

常用补充：

```
git cherry-pick --continue
git cherry-pick --abort
git cherry-pick --no-commit <commit>
```

# **10. 标签管理（Tag）**

标签通常用于标记软件发布版本，例如 RT-Thread v4.1.0、v5.2.0。

| 命令                                   | 作用     |
| ------------------------------------ | ------ |
| `git tag`                            | 查看标签   |
| `git tag v1.0.0`                     | 创建轻量标签 |
| `git tag -a v1.0.0 -m "Release 1.0"` | 创建附注标签 |
| `git show v1.0.0`                    | 查看标签详情 |
| `git tag -d v1.0.0`                  | 删除本地标签 |
| `git push origin v1.0.0`             | 推送指定标签 |
| `git push origin --tags`             | 推送所有标签 |
| `git push origin --delete v1.0.0`    | 删除远程标签 |

获取 RT-Thread 指定版本：

```
git clone https://github.com/RT-Thread/rt-thread.git

cd rt-thread

git tag -l

git checkout v4.1.0
```

注意：直接 checkout 标签通常会进入 detached HEAD（分离头指针）状态。若要基于该版本开发：

```
git switch -c my-rtthread-dev v4.1.0
```

<details>
<summary>分离头指针-解释</summary>

这个涉及 Git 的一个重要概念：**HEAD 到底指向什么？**

先理解正常情况，再看 `detached HEAD`。

## **1. 正常情况下 HEAD 指向分支**

假设你的仓库有两个分支：

```
             master
                │
                ▼
A ─── B ─── C ─── D
                ▲
               HEAD
```

这里：

- `master` 指向提交 D。
- `HEAD` 指向 `master` 分支。
- 你提交新代码时，`master` 会自动向前移动。

## **2. checkout 标签会发生什么？**

假设你有一个标签 `v4.1.0`，它指向提交 B：

```
             master
                │
                ▼
A ─── B ─── C ─── D
      ▲
   v4.1.0
```

执行：

```
git checkout v4.1.0
```

此时：

```
             master
                │
                ▼
A ─── B ─── C ─── D
      ▲
      │
   v4.1.0
      ▲
     HEAD
```

注意：**HEAD 不再指向 master，而是直接指向提交 B。**

这就是 Detached HEAD（分离头指针）。

## **3. 为什么叫分离头指针？**

正常情况下：

```
HEAD → master → commit
```

分离状态：

```
HEAD → commit
```

HEAD 与分支脱离了联系。

如果此时执行：

```
git commit -m "Modify RT-Thread"
```

Git 会创建一个新提交，但不会自动让 `master` 指向它。

如果之后切换到其他分支，这个新提交可能失去分支引用，后续不容易找到。

## **4. 正确做法：基于标签创建分支**

如果你想基于 RT-Thread v4.1.0 进行开发：

```
# 创建分支并切换过去
git switch -c my-rtthread-dev v4.1.0
```

此时结构变成：

```
             master
                │
                ▼
A ─── B ─── C ─── D
      ▲
      │
   v4.1.0
      ▲
      │
 my-rtthread-dev
      ▲
     HEAD
```

现在你就可以正常提交：

```
git add .
git commit -m "Modify RT-Thread"
```

`my-rtthread-dev` 会自动指向新提交。

## **5. 总结**

| 操作                         | HEAD 状态 | 适用场景    |
| -------------------------- | ------- | ------- |
| `git switch master`        | 指向分支    | 正常开发    |
| `git checkout v4.1.0`      | 分离状态    | 查看历史版本  |
| `git switch -c dev v4.1.0` | 指向新分支   | 基于旧版本开发 |

- 想看某个历史版本：直接 checkout 标签即可。
- 想基于某个历史版本继续开发：从标签创建新分支。

</details>

# **11. 子模块管理（Submodule）**

| 命令                                        | 作用                |
| ----------------------------------------- | ----------------- |
| `git submodule add URL PATH`              | 添加子模块             |
| `git submodule status`                    | 查看子模块状态           |
| `git submodule init`                      | 初始化子模块配置          |
| `git submodule update`                    | 检出父仓库记录的子模块版本     |
| `git submodule update --init`             | 初始化并更新            |
| `git submodule update --init --recursive` | 递归初始化所有子模块        |
| `git submodule update --remote`           | 更新到子模块远程跟踪分支的最新提交 |
| `git submodule foreach 'git status'`      | 遍历子模块执行命令         |
| `git submodule deinit PATH`               | 取消子模块初始化          |

### **特别理解两个更新命令**

```
# 使用父仓库记录的 commit
git submodule update --init --recursive

# 跟踪远程分支，更新到远程最新提交
git submodule update --remote
```

子模块有一个很重要的特性：

**父仓库记录的是子模块的 commit，而不是子模块整个目录的所有文件内容。**

例如：

```
Demo_Project/
├── .git/
├── .gitmodules
├── main.c
└── rt-thread/       ← 子模块
```

如果你在 `rt-thread` 中切换了版本，需要在父仓库重新提交子模块引用：

```
git add rt-thread
git commit -m "Update RT-Thread version"
```

# **12. 清理与忽略文件**

| 命令                         | 作用                  |
| -------------------------- | ------------------- |
| `git clean -n`             | 预览将删除的未跟踪文件         |
| `git clean -f`             | 删除未跟踪文件             |
| `git clean -fd`            | 删除未跟踪文件和目录          |
| `git clean -fdx`           | 连被忽略的文件也删除          |
| `git check-ignore -v file` | 查看文件被哪条规则忽略         |
| `git rm --cached file`     | 从 Git 跟踪中移除，但保留本地文件 |
| `git rm -r --cached .`     | 清除所有暂存索引，再重新添加      |

例如，Python 项目可以在 `.gitignore` 中写：

```
# Python
__pycache__/
*.pyc
.venv/

# VS Code
.vscode/

# Build
build/
dist/
*.o
*.elf
*.hex

# Logs
*.log
```

# **13. 高级排查命令**

这些命令在大型项目和嵌入式项目中很有用。

| 命令                          | 作用                |
| --------------------------- | ----------------- |
| `git blame file.c`          | 查看每行代码最后由谁修改      |
| `git blame -L 10,30 file.c` | 查看指定行的修改来源        |
| `git bisect start`          | 开始二分查找 Bug        |
| `git bisect bad`            | 标记当前版本有问题         |
| `git bisect good <commit>`  | 标记已知正常版本          |
| `git bisect reset`          | 退出二分查找            |
| `git reflog`                | 查看 HEAD 和分支指针移动历史 |
| `git fsck --full`           | 检查仓库对象完整性         |
| `git gc`                    | 清理和优化仓库           |

### **重点：git reflog**

假设你不小心执行：

```
git reset --hard HEAD~3
```

发现之前的提交不见了。

可以尝试：

```
git reflog
```

输出类似：

```
abc1234 HEAD@{0}: reset: moving to HEAD~3
def5678 HEAD@{1}: commit: Add motor control
```

恢复：

```
git reset --hard def5678
```

只要对应提交对象还存在，通常就能恢复。

官方文档：[Git 官方命令文档](https://git-scm.com/docs?utm_source=chatgpt.com)

---

# **14. .gitattributes 文件属性**

`.gitignore` 管「哪些文件不跟踪」，`.gitattributes` 管「已跟踪的文件用什么属性」（换行符、diff、语言统计、LFS、导出等）。文件放在仓库根目录，写法是「路径模式 + 属性」。

## 常用命令

| 命令 | 作用 |
|---|---|
| `git check-attr -a -- file.c` | 查看 `file.c` 上所有生效的属性（来自 `.gitattributes`） |
| `git check-attr text eol diff -- file.c` | 只看指定的几个属性 |
| `git check-attr --stdin -a` | 从标准输入读文件路径，批量查看属性（如 `git ls-files \| git check-attr --stdin -a`） |
| `git ls-files --eol` | 查看所有已跟踪文件在 index / 工作区的换行符状态（`i/lf w/crlf attr/text=auto` 这类） |
| `git ls-files --eol file.c` | 只查看指定文件的换行符状态 |
| `git add --renormalize .` | 按最新的 `.gitattributes` 重新规范化已跟踪文件并更新暂存区 |
| `git config --get core.autocrlf` | 查看全局换行符配置，和 `eol` 规则一起判断 |
| `git config merge.<名字>.driver <命令>` | 定义 `.gitattributes` 里引用的自定义合并驱动（例如 `merge.ours.driver true`） |
| `git config --list --show-origin` | 查看所有配置项及其来源文件 |
| `git diff --check` | 检查空白字符 / 冲突标记问题（提交前检查） |

## 常用属性写法

| 写法 | 作用 |
|---|---|
| `* text=auto` | 让 Git 自动判断文本文件并统一换行符 |
| `*.sh text eol=lf` | Shell 脚本固定用 LF |
| `*.bat text eol=crlf` | 批处理固定用 CRLF |
| `*.png binary` | 图片按二进制处理（等价于 `-diff -merge -text`） |
| `*.vsix filter=lfs diff=lfs merge=lfs -text` | 大文件交给 Git LFS 管理（需先 `git lfs track "*.vsix"`） |
| `docs/ export-ignore` | `git archive` 打包时不包含 `docs/` |
| `*.c linguist-language=C` | 让 GitHub 的语言统计按指定语言算 |

## 例：合并时保留当前分支的版本（`merge=ours`）

场景：仓库里有 `dev` 和 `feature` 两个分支，`config.ini` 想在合并进 `dev` 时始终保留 `dev` 的版本（常见于本机配置、板级参数等文件）。

**1. 在项目根目录建 `.gitattributes`：**

```gitattributes
config.ini merge=ours
```

`merge=ours` 的意思是：这个文件用名为 `ours` 的合并驱动（`ours` 只是名字，不是 Git 内置行为）。

**2. 定义这个合并驱动：**

```bash
git config merge.ours.driver true
```

`true` 表示合并时直接返回成功、不写入新内容，于是当前分支（`dev`）里的 `config.ini` 保持不变。

**配置级别：** 不带 `--global` 时，`git config` 只改当前仓库的 `.git/config`。

| 命令 | 作用范围 | 配置文件 |
|---|---|---|
| `git config ...` | 当前仓库 | `.git/config` |
| `git config --global ...` | 当前用户的所有仓库 | `~/.gitconfig` |
| `git config --system ...` | 整个系统的所有用户 | Git 安装目录下的配置 |

想全局使用：`git config --global merge.ours.driver true`；查看配置来源：`git config --list --show-origin`。项目专用的驱动用默认的本地配置就行，不必污染全局配置。

**3. 效果：**

| 分支 | `config.ini` |
|---|---|
| `dev` | `IP=192.168.1.100`、`PORT=8080` |
| `feature` | `IP=192.168.1.200`、`PORT=9000` |

在 `dev` 上 `git merge feature` 后，仍保留 `dev` 的 `IP=192.168.1.100`、`PORT=8080`。

**注意：**

- `.gitattributes` 要提交到仓库，队友才拿得到规则；`merge.ours.driver` 是本地 git config，不会随仓库走，队友要各自配（或配 `--global`）。
- 只对正常的三方合并（两边都改了这个文件）有意义，不能理解成「这个文件永远不会被其他 Git 操作改」：`rebase` / `cherry-pick` 的 ours / theirs 方向与 `merge` 相反，且只有一方改动时 Git 可能直接采用改动、不调用合并驱动。

---

# **15. git config 查看特定级别的配置**

优先级：**local（当前仓库 `.git/config`） > global（当前用户 `~/.gitconfig`） > system（Git 安装目录下的配置）**；命令行的 `-c` 又高于这三层。

## 只看某一层或某一项

| 目的 | 命令 |
|---|---|
| 只看当前仓库（local） | `git config --local --list` |
| 只看当前用户（global） | `git config --global --list` |
| 只看整个系统（system） | `git config --system --list` |
| 只看指定的配置文件 | `git config --file <配置文件路径> --list` |
| 只看全局里的某一项 | `git config --global --get user.name` |
| 按前缀查全局里的所有 `user.*` | `git config --global --get-regexp '^user\.'` |

## 看生效值和来源

| 目的 | 命令 |
|---|---|
| 所有配置合并后的生效值 | `git config --list` |
| 标注来源文件 | `git config --list --show-origin` |
| 标注作用范围（system / global / local） | `git config --list --show-scope`（Git 2.26+） |
| 某项最终生效值 | `git config --get user.email` |
| 某项来自哪一层、哪个文件 | `git config --show-origin --get user.email` |
| 某项在所有层的值 | `git config --show-scope --get-all user.email` |

> `git config --get user.name` 是多层合并后的最终值；`git config --global --get user.name` 只看全局层，全局没设就是空。排查「这个配置哪来的」最常用 `git config --list --show-origin`。

---

# <div align="center">[常用指令](#0)</div>

```bash
git clone --recurse-submodules URL
git submodule add URL PATH
git submodule update --init --recursive
git submodule update --remote
git submodule status
git submodule init
git submodule update
git submodule foreach 'git fetch'
git submodule foreach 'git status'

git clean -f
git clean -fd
git clean -fdx
git check-ignore -v 文件路径
git rm --cached 文件路径
git rm -r --cached .

git branch -M name
git branch
git branch -a
git branch -r
git branch -v
git switch dev
git switch -c dev
git branch -d dev
git branch -D dev
git branch -m old new

git merge dev
git merge --abort
git merge --no-ff dev
git rebase dev
git rebase --abort

git cherry-pick 提交ID
git cherry-pick --abort
git cherry-pick --no-commit 提交ID

git remote add origin URL
git remote remove origin
git remote rename old new
git remote set-url origin URL
git remote set-head origin -a
git remote show origin
git ls-remote origin

git fetch --all
git pull --rebase
git push -u 远程仓库名称 分支名称 (git push --set-upstream 远程仓库名称 分支名称)
git push 远程仓库名称 --delete 分支名称
git push --force-with-lease


git log --oneline --graph --all
git log -n 提交次数
git log --author="张三"
git log --since="2026-01-01"
git show
git show 提交ID
git show --stat

git restore .
git restore --staged .
git reset --soft HEAD~1
git reset --mixed HEAD~1
git reset --hard HEAD~1
git revert 想要撤销的指定提交
git commit --amend

git stash push -m "描述"
git stash list
git stash pop
git stash apply
git stash drop
git stash clear

git tag
git tag 标签名
git tag -d 标签名
git push origin 标签名
git push origin --delete 标签名
git push origin --tags
```
