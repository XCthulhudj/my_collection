# 2026-12-19 工作区三件套笔记补在线链接

- 时间 / 会话：2026-12-19
- 目标：把 `https://6b263a22a7b5f66f8f2c2d6c--quiet-granita-a1e5b9.netlify.app/` 写入 `notes/Recommended-Configurations/agents-constraint-template/README.md`，并补上索引
- 状态：已完成
- 分支 / 环境：`main`；Windows

## 做了什么

| 文件 | 变更 | 原因 |
|---|---|---|
| `notes/Recommended-Configurations/agents-constraint-template/README.md` | 原来是 0 字节，写入标题、返回链接、Netlify 在线版链接，以及页面上三份模板的说明（AGENTS.md / CONTEXT.md / STAGE.md + ZIP 下载） | 用户要求把链接加到这个 README |
| `notes/Recommended-Configurations/README.md` | 大类索引表新增「工作区三件套」一行 | 新主题登记 |
| `notes/README.md` | 推荐配置表新增一行 | 笔记总索引同步 |
| `README.md` | 根入口推荐配置表新增一行 | 根索引同步 |
| `STRUCTURE.md` | §3 目录树 Recommended-Configurations 下补 agents-constraint-template | 结构说明同步 |

## 验证

| 检查项 | 命令 / 方法 | 结果 |
|---|---|---|
| 链接可达 | `Invoke-WebRequest` 访问 URL | HTTP 200，标题「工作区三件套 — 给 AI 的通用项目约束模板」 |
| 本地链接校验 | `build\scripts\check-links.ps1 -Quiet` | 通过（见任务报告） |

## 关键决策与参数

- 链接带 `6b263a22a7b5f66f8f2c2d6c--` 前缀，属 Netlify deploy preview 地址，重新部署可能变；如换正式域名需同步更新 README。

## 遗留与下一步

- 相关文件：[agents-constraint-template/README.md](../notes/Recommended-Configurations/agents-constraint-template/README.md)