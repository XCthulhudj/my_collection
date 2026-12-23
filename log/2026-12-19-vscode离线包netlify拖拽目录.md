# 2026-12-19 建 Netlify 拖拽部署目录 website-netlify

- 时间 / 会话：2026-12-19
- 目标：从 `notes/Recommended-Configurations/vscode-extension/package/` 复制出一份可直接拖到 Netlify 部署的文件夹 `website-netlify/`
- 状态：已完成
- 分支 / 环境：`main`；Windows

## 做了什么

| 文件 | 变更 | 原因 |
|---|---|---|
| `notes/Recommended-Configurations/vscode-extension/website-netlify/` | 新建：复制 `package/` 的 `index.html` 和 22 个 `.vsix`（共约 235.4 MB） | 用户要求放到这个目录，方便拖拽部署 Netlify |
| `.../website-netlify/_headers` | 新建：`/*.vsix` 加 `Content-Disposition: attachment`、`Content-Type: application/octet-stream`、缓存 1 天 | 部署后点链接直接下载 |
| `.../website-netlify/README.md` | 新建：说明站点内容、部署步骤、Netlify 单文件 10 MB 建议、与 `package/` 的同步关系 | 目录索引 |
| `.../vscode-extension/README.md` | 第 11 节补一段：想上线就把 website-netlify 拖到 Netlify Drop | 入口提示 |
| `.../package/README.md` | 补一句指向 website-netlify | 两个目录互相可跳转 |
| `STRUCTURE.md` | §3 树里 vscode-extension 行补 website-netlify 说明 | 结构说明同步 |

## 验证

| 检查项 | 命令 / 方法 | 结果 |
|---|---|---|
| 站点文件 | 统计 `website-netlify/` | 22 个 `.vsix` + `index.html` + `_headers` + `README.md`，约 235.4 MB |
| 下载页链接 | 解析 `index.html` 的 `href` | 22 个链接全部指向同目录存在的 `.vsix` |
| 本地链接校验 | `build\scripts\check-links.ps1 -Quiet` | 通过（见任务报告） |

## 关键决策与参数

- 用**复制**而不是硬链接：文件夹拷走、压缩、拖拽都不会出问题，代价是多占约 235 MB 磁盘。
- 没有在仓库根目录加 `netlify.toml`，因为这次是「拖拽文件夹」部署，不需要仓库级配置；`_headers` 放在站点文件夹里，拖拽部署时会一起生效。
- 没往 `.gitignore` 加任何东西；`website-netlify/` 里的 `.vsix` 同样超过 GitHub 单文件 100 MB 限制，**不要把这批 vsix 提交到 Git**。

## 遗留与下一步

- 以后 `package/` 里增删包时，要把变化同步到 `website-netlify/`（脚本：复制 `*.vsix`、`index.html`）。
- 相关文件：`website-netlify/README.md`（目录已删除）、`package/README.md`（目录已删除）