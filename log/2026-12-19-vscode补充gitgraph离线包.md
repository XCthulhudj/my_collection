# 2026-12-19 VS Code 离线包补 Git Graph

- 时间 / 会话：2026-12-19
- 目标：把推荐清单里的 Git Graph 也下载成离线安装包放进 `package/`
- 状态：已完成
- 分支 / 环境：`main`；Windows

## 做了什么

| 文件 | 变更 | 原因 |
|---|---|---|
| `notes/Recommended-Configurations/vscode-extension/package/mhutchie.git-graph-1.30.0.vsix` | 新增 Git Graph 离线包（354,158 字节） | 用户要求下载 Git Graph |
| `notes/Recommended-Configurations/vscode-extension/package/README.md` | 说明改为共 22 个、约 235.4 MB，补 Git Graph；索引表加一行；表后统计「推荐（未装）4 个、通用包 18 个」 | 与包内容一致 |
| `notes/Recommended-Configurations/vscode-extension/README.md` | 第 11 节离线包说明同步为 22 个、补 Git Graph | 同上 |
| `notes/README.md`、`notes/Recommended-Configurations/README.md` | 描述里补「+ Git Graph（离线安装包 22 个）」 | 索引同步 |
| `STRUCTURE.md` | 目录树 vscode-extension 注释 21 → 22 个（含 Git Graph） | 结构说明同步 |

## 验证

| 检查项 | 命令 / 方法 | 结果 |
|---|---|---|
| 版本来源 | Marketplace `extensionquery` 查 `mhutchie.git-graph`，flags=914（最新版） | 最新稳定版 1.30.0，targetPlatform 为空（通用包） |
| 包完整性 | `System.IO.Compression.ZipFile` 打开，检查 `extension.vsixmanifest` 与 `extension/package.json` | 可读，manifest 存在，`mhutchie.git-graph@1.30.0` |
| 文件数与总大小 | `Get-ChildItem package -Filter *.vsix` | 22 个，246,872,687 字节（约 235.4 MB） |
| 索引对应 | 统计 `*.vsix` 与 README 里的 `.vsix` 链接 | 22 个文件、22 个链接，一一对应 |
| 是否已安装 | 第 10 节已装 18 个不含 Git Graph | 仅下载离线包，未执行安装 |
| 本地链接校验 | `build\scripts\check-links.ps1 -Quiet` | 通过（见任务报告） |

## 关键决策与参数

- Git Graph 取自推荐清单 §2「通用必装」，package README 中与其他三个一起标注「推荐（未装）」。
- 通用包（无平台后缀），4 个 win32-x64 平台包不变。

## 遗留与下一步

- 相关文件：[package/README.md](../notes/Recommended-Configurations/vscode-extension/package/README.md)