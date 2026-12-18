# Vim 笔记

[← 返回笔记索引](../../../README.md)

Vim（Vi IMproved）是**基于终端的文本编辑器**，全靠键盘命令操作、不依赖鼠标。Linux 服务器、嵌入式开发板、Git 提交信息编辑都常遇到它。日常写代码还是用 VS Code，这份记的是"**遇到 Vim 能操作**"的程度。

## 1. 特点

- 轻量，不需要图形界面，终端里就能编辑文件；
- 键盘操作效率高，移动/编辑可以组合成动作（如 `d2w` 删两个词）；
- 支持多种语言的语法高亮、补全、插件；
- 几乎所有 Linux / RTOS / 嵌入式环境都自带（或能装）。

## 2. 三种常用模式

| 模式 | 作用 | 怎么进入 |
|---|---|---|
| Normal Mode（普通模式） | 执行命令（移动、删除、复制…） | 打开文件默认就在这；任意模式按 `Esc` 回来 |
| Insert Mode（插入模式） | 输入文字 | `i`（光标前插入）/ `a`（后插入）/ `o`（新起一行） |
| Command Mode（命令模式） | 保存、退出、替换等 | Normal 下按 `:` |

```text
          i / a / o / c
Normal ───────────────▶ Insert
   ▲                       │
   │──────── Esc ──────────┘
   │
   │  : 进入 Command，回车后回到 Normal
```

左下角显示 `-- INSERT --` 就说明在插入模式；没有显示就是普通模式。

## 3. 最常用的操作

**进入 / 退出编辑模式**

| 按键 | 作用 |
|---|---|
| `i` | 进入插入模式（光标前） |
| `Esc` | 退回普通模式 |
| `:wq` + Enter | 保存并退出 |
| `:q!` + Enter | 不保存强制退出 |
| `:x` 或 `ZZ` | 保存并退出（`ZZ` 不需要按 `:`） |
| `:w` + Enter | 只保存不退出 |

**编辑当前行**

| 按键 | 作用 |
|---|---|
| `dd` | 删除当前行 |
| `yy` | 复制当前行 |
| `p` / `P` | 粘贴到光标后 / 前 |
| `x` | 删除光标处一个字符 |
| `u` | 撤销 |
| `Ctrl + r` | 重做 |
| `>>` / `<<` | 当前行缩进一格 / 取消缩进 |
| `.` | 重复上一次编辑操作 |

**移动**

| 按键 | 作用 |
|---|---|
| `h j k l` | 左 / 下 / 上 / 右 |
| `w` / `b` | 下一个 / 上一个词 |
| `0` / `$` | 行首 / 行尾 |
| `gg` / `G` | 文件开头 / 结尾 |
| `123G` | 跳到第 123 行 |
| `:123` + Enter | 同上 |
| `/关键字` + Enter | 向下搜索，`n` 下一个、`N` 上一个 |
| `%` | 光标处括号跳到配对括号 |

**替换**

```vim
:s/old/new/        " 当前行第一个
:%s/old/new/g      " 全文替换
:%s/old/new/gc     " 全文替换，每次确认
```

**可视化模式**

| 按键 | 作用 |
|---|---|
| `v` | 按字符选择 |
| `V` | 按行选择 |
| `Ctrl + v` | 块选择 |
| 选中后 `y` / `d` | 复制 / 删除 |

**窗口与设置**

| 命令 | 作用 |
|---|---|
| `:sp 文件` / `:vsp 文件` | 水平 / 垂直分屏 |
| `Ctrl + w w` | 切换分屏 |
| `:set number` / `:set nonumber` | 显示 / 隐藏行号 |
| `:set tabstop=4 shiftwidth=4 expandtab` | 缩进设置（临时） |
| `:help` | 打开帮助，`:q` 退出 |

## 4. 为什么 Git 会用 Vim

Git 执行 `git commit`（不带 `-m`）时会调用系统默认编辑器写提交说明。Linux 上默认往往是 Vim，于是进来就是 Vim 界面——这时候记住 **`i` 输入 → `Esc` → `:wq` 保存退出** 就够了。

不想用 Vim，就把默认编辑器换成 VS Code：

```powershell
git config --global core.editor "code --wait"
```

`--wait` 很关键：告诉 Git 等 VS Code 窗口关闭后再继续提交。其他常见配置：

| 编辑器 | 配置 |
|---|---|
| VS Code | `git config --global core.editor "code --wait"` |
| Notepad++ | `git config --global core.editor "'C:/Program Files/Notepad++/notepad++.exe' -multiInst -nosession"` |
| 记事本 | `git config --global core.editor "notepad"` |
| 临时用一条命令 | `git commit -m "说明"`（直接给消息，不进编辑器） |

配置完验证：`git config --global --get core.editor`。

## 5. 最小 `~/.vimrc`

写代码更顺手的基础配置（Windows 上路径是 `%USERPROFILE%\_vimrc`）：

```vim
set number            " 显示行号
set tabstop=4         " Tab 显示宽度
set shiftwidth=4      " 自动缩进宽度
set expandtab         " Tab 转空格
set autoindent        " 自动缩进
set ignorecase        " 搜索忽略大小写
set smartcase         " 有大写时区分大小写
syntax on             " 语法高亮
```

> 改完 `~/.vimrc` 重启 vim 生效；临时改设置用 `:set xxx`。

## 6. 常见坑

| 现象 | 原因 / 解决 |
|---|---|
| 打开后按字母键乱跳，打不进字 | 还在 Normal 模式，按 `i` 进插入模式 |
| 输入中文后 Esc 按了没反应 | 中文输入法还在，先切回英文再按 Esc（或给输入法设切换快捷键） |
| 想退出卡住，动不了 | 按 `Esc` 回 Normal，再 `:q!` 强退 |
| 保存时提示 `E212: 无法打开文件写入` | 文件只读或没有权限，用 `:w !sudo tee %`（Linux）或改权限 |
| `:wq` 被当成普通文字敲进文件里 | 没退回 Normal 模式，按 `Esc` 再输 |
| 打开超大文件很卡 | 关行号/语法高亮：`:syntax off`、`:set nonumber` |
| 换行符问题（CRLF） | `:set ff=unix` / `:set ff=dos` 后保存 |
| 找不到 `vim` 命令 | Windows 没有自带，直接编辑文件用 VS Code；Git Bash 里通常有 vim |

## 7. 和 VS Code 的区别

| 对比 | Vim | VS Code |
|---|---|---|
| 操作方式 | 键盘命令为主 | 图形界面 |
| 鼠标 | 非必需 | 支持 |
| 资源占用 | 很低 | 相对较高 |
| 学习成本 | 较高 | 较低 |
| 适用场景 | 终端、服务器、开发板、Git 提交 | 日常开发 |

**建议**：平时用 VS Code 开发 STM32、RT-Thread、Git 项目，不必为了 Git 专门学 Vim，配好 `core.editor` 就好；Vim 记到"能进能退、能改几行"的程度即可。想在 VS Code 里用 Vim 键位可以装 `vscodevim.vim` 扩展，不过那属于另一个话题。
