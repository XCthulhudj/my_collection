# 2026-12-26 vscode-profile-sync 快捷键补缺

- 时间 / 会话：2026-12-26 12:04（Asia/Shanghai），本次会话
- 目标：为 `app/toolkits/vscode-profile-sync` 增加「快捷键补缺」：只把 Default Profile 的 `keybindings.json` 中缺失的规则追加到其他用户自建 Profile
- 状态：已完成
- 分支 / 环境：`main`；Windows 10 x64；测试用 `.venv`（Python 3.14.7）；运行产物依赖 Windows 自带 PowerShell 5.1 / .NET Framework，不依赖 Python

## 做了什么

| 文件 | 变更 | 原因 |
|---|---|---|
| `app/toolkits/vscode-profile-sync/vscode-profile-sync-terminal/profile-sync-core.ps1`、`vscode-profile-sync-gui/profile-sync-core.ps1` | 新增 JSONC 解析、快捷键快照（Missing / Already / Conflicts）、原文追加、备份、原子写入与写后复核；两份副本字节一致 | 快捷键补缺核心逻辑 |
| `.../vscode-profile-sync-terminal/vscode-profile-sync.ps1` | 新增 `-Keybindings` 开关与快捷键补缺流程（预览、选择、确认、结果）；不带该开关时原扩展流程不变 | 终端入口 |
| `.../vscode-profile-sync-gui/vscode-profile-sync-gui.ps1` | 主窗口右上角新增「快捷键补缺…」按钮和独立窗口：逐条勾选、全选/清空、冲突与读取失败提示、确认与结果提示 | GUI 入口 |
| `.../vscode-profile-sync-gui/vscode-profile-sync-gui.exe`、`.../vscode-profile-sync-terminal/vscode-profile-sync.exe` | 重新编译（1.2.0），已内嵌新脚本 | 让 exe 直接包含新功能 |
| `.../vscode-profile-sync/README.md`、两个子目录的 README.md、`app/toolkits/README.md`、`app/README.md` | 补充快捷键补缺的入口、规则、备份目录和建议命令 | 文档同步 |
| `.../vscode-profile-sync-gui/preview.png` | 更新主窗口截图，显示新按钮 | 文档配图同步 |
| `.../vscode-profile-sync/tests/test_keybindings.py` | 新增 6 项自动化测试：JSONC 解析、快照、应用/备份、子集、终端预览只读、GUI 冒烟 | 回归验证 |
| `log/INDEX.md` | 顶部新增本记录 | 索引同步 |

## 验证

| 检查项 | 命令 / 方法 | 结果 |
|---|---|---|
| 快捷键补缺自动化测试 | `.venv\Scripts\python.exe -m unittest discover -s app\toolkits\vscode-profile-sync\tests -t app\toolkits\vscode-profile-sync\tests -p "test_keybindings.py" -v` | 通过：6 项 |
| 既有扩展功能回归 | 开发测试集（终端扩展 + GUI worker + 交付检查） | 通过：25 项 |
| GUI EXE 实流程 | 用 v1.2.0 `vscode-profile-sync-gui.exe` 打开「快捷键补缺…」，全选 7 条 → 确认 → 补入 → 复核；坏 JSON 的 Gamma 保持读取失败、冲突被跳过 | 通过：Alpha 3、Beta 1、Delta 3；Beta 的 `other.command` 未被覆盖；备份 2 份 |
| 真实 VS Code 只读预览 | `vscode-profile-sync.exe -Keybindings -AllProfiles -Preview` | 通过，退出码 0：Default 12 条；FPGA 可补 1 / 冲突 4，ST 可补 3 / 冲突 4，esp 可补 3 / 冲突 4；未写入任何文件 |
| EXE 内嵌脚本 | 检查 exe 含当前 ps1 字节并与构建工具对齐 | 通过 |
| 收尾检查 | 关闭截图用 GUI，检查进程 / `%TEMP%` / 备份目录 | 通过：无残留 |

## 关键决策与参数

- 只做**追加缺失**：同一 JSON 结构（属性顺序无关）已存在则跳过；`key`（Windows 上 `win` 优先，其次 `key`）相同但规则不同即视为冲突并跳过，**即使 `when` 不同也不覆盖**（保守规则）。不删除目标条目。
- 目标 `keybindings.json` 不存在时创建；已存在时保留注释和格式，只把新条目追加到数组末尾。不会修改 Default。
- 写入前备份原目标文件到 `User\profile-sync-backups\<时间戳>\<profile-location>\keybindings.json`；若写入前读到文件已被修改则取消该 Profile 的写入；写入后用同一 JSONC 解析器复核。
- 冲突 / 读取失败的 Profile 不会被修改；GUI 默认不勾选任何条目，需手动选择或「全选可补」。
- `-Keybindings` 是可选模式；不加时扩展补缺行为与之前一致。设置、snippets、tasks、MCP 暂不处理。
- 版本：exe 1.2.0。

## 遗留与下一步

- 真实 Profile 仅做了只读预览，未执行写入；用户可在 GUI 里核对冲突清单后再应用。
- 暂未做 settings 补缺；后续如要做，沿用同样的「只补缺、预览、备份、复核」边界。
- 现有工作区 `X.code-workspace` 的暂存修改为任务开始前已有，未触碰。
- 相关文件：[工具说明](../app/toolkits/vscode-profile-sync/README.md)、[GUI 说明](../app/toolkits/vscode-profile-sync/vscode-profile-sync-gui/README.md)、[终端说明](../app/toolkits/vscode-profile-sync/vscode-profile-sync-terminal/README.md)

## 后续调整（12:43）：快捷键补缺界面可读性

- 用户反馈：「快捷键补缺，显示有点不清晰啊，不好看懂」。
- GUI 快捷键补缺窗口改为更容易看懂的结构：
  - 标题下直接说明「只补缺失，不覆盖已有；同一个按键已被占用时会跳过」。
  - 顶部统计改成两句完整的话，不再使用「同键冲突」这类术语；直接说「可补 N 条」「有 N 条因按键已被占用而跳过」「N 个 Profile 的配置文件无法读取」。
  - 清单从单列长文本改为四列表格：目标 Profile / 快捷键 / 命令 / 条件或备注；「带参数」「移除规则」「系统级」在备注列分开显示。
  - 下方单独用「已跳过 / 无法读取（请留意）」区域，用完整句子说明哪个 Profile 的哪个按键为什么跳过、读取失败不会改。
  - 按钮改为「全选可补项 / 全部取消 / 补入所选…」；确认和结果提示按 Profile 列出新增条数，并说明原有快捷键和注释未被修改。
  - 终端预览同步换掉「同键冲突 / 冲突跳过」等术语，改为「按键被占用而跳过」。
  - 新增 `vscode-profile-sync-gui/keybindings-preview.png` 截图，并写进 GUI README；README 同步新按钮名与分列说明。
- 验证：6 项快捷键补缺测试、25 项既有回归再次通过；在临时 Profile 上用新窗口全选 7 条 → 确认 → 补入，结果按 Profile 列出 Alpha 3 / Beta 1 / Delta 3，Beta 的 `other.command` 未被覆盖，备份 2 份。
- 版本：exe 1.2.1。
