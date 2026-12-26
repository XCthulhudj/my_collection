# html_demo

HTML 静态页面示例，配合 [HTML 笔记](../../notes/Programming-Language/html/README.md) 使用。

## 目录结构

```text
html_demo/
├── site/index.html    # 最小标签示例（h1~h6、p、span、article/section/header，样式内联）
├── site1/             # 「我的第一个网站」：单页 + favicon.ico，按钮演示 JS alert
├── site2/             # 「今日小清单」待办清单：HTML + CSS + JS，数据存 localStorage
└── launch.cmd         # Windows 批处理：输入目录后启动 python -m http.server 8080 并打开浏览器
```

## 各示例

| 页面 | 入口 | 说明 |
|---|---|---|
| 基础标签示例 | [site/index.html](site/index.html) | 标题层级、段落与行内元素、语义化容器，样式内联 |
| 我的第一个网站 | [site1/index.html](site1/index.html) | 「你好，世界！」单页 + 按钮（`alert`），配 `favicon.ico`；说明见 [site1/README.md](site1/README.md) |
| 今日小清单（待办清单） | [site2/index.html](site2/index.html) | 三个文件（`index.html` / `style.css` / `script.js`）的待办清单，支持添加 / 勾选 / 删除，数据存 `localStorage`；说明见 [site2/README.md](site2/README.md) |

## 运行

- 纯静态页面直接双击浏览器打开 `site/index.html`、`site1/index.html` 即可；
- `site2` 需要加载同目录的 CSS / JS，建议用本地 HTTP 服务器：

```powershell
cd code\html_demo\site2
python -m http.server 8080 --bind 127.0.0.1
# 浏览器访问 http://127.0.0.1:8080/
```

- 也可以双击 `launch.cmd`：按提示输入站点目录后，它会启动 `python -m http.server 8080 --bind 127.0.0.1` 并打开浏览器。

> `site/index.html` 里的 `<code>` 标签用于展示标签名本身，因此源文件中写作 `&lt;h1&gt;` 这类实体；浏览器渲染后显示为 `<h1>`。
