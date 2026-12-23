# 2026-12-19 VS Code 离线包补 Todo Tree

- 时间 / 会话：2026-12-19
- 目标：把推荐清单里的 Todo Tree 也下载成离线安装包放进 `package/`
- 状态：已完成
- 分支 / 环境：`main`；Windows

## 做了什么

| 文件 | 变更 | 原因 |
|---|---|---|
| `notes/Recommended-Configurations/vscode-extension/package/gruntfuggly.todo-tree-0.0.226.vsix` | 新增 Todo Tree 离线包（602,280 字节） | 用户要求补 Todo Tree |
| `notes/Recommended-Configurations/vscode-extension/package/README.md` | 说明改为「第 10 节 18 个 + 附 Error Lens、Todo Tree，共 20 个，约 235.1 MB」，清单加一行 | 与包内容一致 |
| `notes/Recommended-Configurations/vscode-extension/README.md` | 第 11 节离线包说明同步为 20 个、补 Todo Tree | 同上 |
| `notes/README.md`、`notes/Recommended-Configurations/README.md` | 描述里补「+ Error Lens / Todo Tree（离线安装包 20 个）」 | 索引同步 |
| `STRUCTURE.md` | 目录树 vscode-extension 注释 19 → 20 个（含 Error Lens、Todo Tree） | 结构说明同步 |

## 验证

| 检查项 | 命令 / 方法 | 结果 |
|---|---|---|
| 版本来源 | Marketplace `extensionquery` 查 `gruntfuggly.todo-tree`，flags=914（最新版） | 最新稳定版 0.0.226，targetPlatform 为空（通用包） |
| 包完整性 | `System.IO.Compression.ZipFile` 打开，检查 `extension.vsixmanifest` 与 `extension/package.json` | 可读，manifest 存在，`Gruntfuggly.todo-tree@0.0.226` |
| 文件数与总大小 | `Get-ChildItem package -Filter *.vsix` | 20 个，约 235.1 MB |
| 是否已安装 | 已知第 10 节清单里的 18 个不含 Todo Tree | 仅下载离线包，未执行安装 |
| 本地链接校验 | `build\scripts\check-links.ps1 -Quiet` | 通过（见任务报告） |

## 关键决策与参数

- Todo Tree 取自推荐清单 §2「通用必装」，不属于第 10 节已装扩展，package README 里和 Error Lens 一起注明「本工作区未装」。
- 通用包（无平台后缀）。

## 遗留与下一步

- 相关文件：[package/README.md](../notes/Recommended-Configurations/vscode-extension/package/README.md)