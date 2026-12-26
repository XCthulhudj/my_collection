# VS Code Profile 扩展同步 · 终端版

把 **Default Profile** 里已经安装的扩展补到其他自定义 Profile；也可以按「只补缺」方式补快捷键。扩展补缺只安装目标缺少的扩展；快捷键补缺只把 Default 的 `keybindings.json` 中目标没有的规则追加到目标，不覆盖、不删除目标已有快捷键，也不改设置或代码片段。

这是原始终端工具的便携整理版：菜单、参数和输出行为保持不变；解压后即可直接运行，无需安装 Python、Node 或任何额外组件。`vscode-profile-sync.exe` 是单文件 .NET Framework 4.x 启动器（Windows 自带），内嵌脚本并调用系统自带的 Windows PowerShell 5.1+；同目录的 `.cmd` / `.ps1` 也可以继续使用。

## 直接使用

在 Windows 资源管理器打开解压后的 `vscode-profile-sync-terminal` 目录，双击 **`vscode-profile-sync.exe`**。如果系统对未签名 EXE 有 SmartScreen 提示，请先核对文件来源与 `dist/SHA256SUMS.txt`；同目录的 `vscode-profile-sync.cmd` 是等价备用入口。

会看到类似下面的菜单：

```text
源：Default Profile，共 22 个扩展。
  [1] FPGA  —— 缺 9 个（目标已有 14 个）
  [2] ST    —— 缺 9 个（目标已有 31 个）
  [3] esp   —— 缺 10 个（目标已有 13 个）

请输入目标 Profile 的序号或名称，多个用逗号分隔；输入 A 同步全部，Q 退出
```

输入 `3` 或 `esp`，也可以 `1,3`，或者 `A` 同步全部自建 Profile。工具会先列出将要安装的扩展，再询问是否确认；只有输入 `y` 才会执行安装。

也可以在目录中打开 PowerShell 运行：

```powershell
& .\vscode-profile-sync.ps1
```

## 常用参数

| 参数 | 作用 |
|---|---|
| `-Preview` | 只显示缺少的扩展和将执行的安装命令，不安装 |
| `-TargetProfile "FPGA","esp"` | 直接指定目标，支持多个名称，跳过目标选择菜单 |
| `-AllProfiles` | 同步到所有用户自建的命名 Profile（排除 Default 和 VS Code 内置 Profile，例如 Agents） |
| `-Yes` | 跳过 `y` 确认，直接安装（适合确认过列表后的批处理） |
| `-CodeCommand` | 指定 VS Code CLI 命令或完整路径；默认 `code`，可传 `code-insiders` |
| `-UserDataDir` | 指定 VS Code 的 User 数据目录；一般不用填，工具会自动定位 |
| `-Keybindings` | 进入快捷键补缺模式：只处理 `keybindings.json`，不动扩展；可与 `-Preview`、`-TargetProfile`、`-AllProfiles`、`-Yes` 组合 |

示例：

```powershell
# 安全预览，不修改任何 Profile
.\vscode-profile-sync.ps1 -TargetProfile FPGA -Preview

# 将 Default 的缺失扩展补到 FPGA 和 esp；会先询问一次
.\vscode-profile-sync.ps1 -TargetProfile FPGA,esp

# 不需要交互：同步所有自建 Profile
.\vscode-profile-sync.ps1 -AllProfiles -Yes
```

> 在 cmd 中传多个目标时，可以写 `"FPGA","esp"`；在 PowerShell 里可以用 `-TargetProfile FPGA,esp`。

## 快捷键补缺

加 `-Keybindings` 后进入快捷键补缺模式（不带它时行为与原来的扩展补缺相同）：

```powershell
# 只看 Default 的快捷键缺哪些（只读，不写文件）
.\vscode-profile-sync.ps1 -Keybindings -AllProfiles -Preview

# 给指定 Profile 补快捷键（会先列出将要追加的规则并询问确认）
.\vscode-profile-sync.ps1 -Keybindings -TargetProfile "esp","ST"

# 直接补，不再询问
.\vscode-profile-sync.ps1 -Keybindings -AllProfiles -Yes
```

快捷键补缺规则：

- 只读 Default Profile 的 `keybindings.json`（`User\keybindings.json`）和各用户自建 Profile 的 `User\profiles\<location>\keybindings.json`。
- 只在目标缺少该规则时追加到目标数组末尾；目标已有完全相同的规则会跳过。
- 同一按键在目标里已有别的规则（`command` / `when` 不同）视为按键已被占用并跳过，**不覆盖、不删除**目标已有规则。
- 保留目标原有注释、空白和格式；只给新增条目加必要逗号和缩进。
- 写入前备份原文件到 `User\profile-sync-backups\<时间戳>\<profile-location>\keybindings.json`；写入后重新解析复核。
- 某个 Profile 的 `keybindings.json` 解析失败时只在列表中显示读取失败，不影响其他 Profile。

## 工作原理与边界

- 运行前只读查询 `code --list-extensions`（Default）和 `code --profile <名称> --list-extensions`，通过 `%APPDATA%\Code\User\globalStorage\storage.json` 的 `userDataProfiles` 只读取自定义 Profile 名称；不读取或输出其中的其他配置。
- 缺失列表 = Default 的扩展 ID 集合 − 目标 Profile 的扩展 ID 集合。已有额外扩展保持不变。
- 仅在确认后执行 `code --profile "<名称>" --install-extension <扩展ID> --force`；安装完成后重新读取目标列表核实，若仍缺失会报告并非零退出。
- 只覆盖 VS Code 能通过 CLI 列出的扩展；**WSL、SSH、Dev Container 等远程窗口中的扩展**不在此列表内，需分别在远程环境中管理。
- 只从 Default 同步到目标 Profile，不反向删除。扩展补缺不改设置、快捷键或代码片段；快捷键补缺只追加 `keybindings.json` 的缺失规则，不处理 settings、snippets、tasks 等。
- 安装时使用扩展 ID，不指定旧版本；目标 Profile 获得的是当时 VS Code/Marketplace 提供的版本。安装后如果 VS Code 提示重新加载窗口，请按提示操作。
- VS Code 稳定版与 Insiders 的 Profile 数据是分开的；使用 `-CodeCommand code-insiders` 时会自动定位对应 User 目录，特殊安装位置可用 `-UserDataDir` 指定。

## 文件

```text
vscode-profile-sync-terminal/
├── vscode-profile-sync.exe   # Windows 双击入口（EXE 启动器）
├── vscode-profile-sync.cmd   # 备用入口（cmd + PowerShell）
├── vscode-profile-sync.ps1   # 终端交互主程序
├── profile-sync-core.ps1     # 共享核心逻辑（必须与主程序放在一起）
└── README.md
```

EXE 已内嵌上述 `.ps1` 脚本，可单独拷走运行；`.cmd` / `.ps1` 是脚本式备用入口，使用时需要把同目录的三个脚本放在一起。

## 说明

- 如果提示找不到 VS Code 命令行，请确认已安装 VS Code 且 `code` 在 PATH 中，或通过 `-CodeCommand` 指定 `code.cmd` 的完整路径。
- 安装扩展时会联网访问 Marketplace；`-Yes` 前请先用 `-Preview` 确认列表。
- 同目录的 GUI 版提供相同能力：勾选 Profile、查看缺失预览、确认后同步并在窗口里显示进度与结果。
