# site2：网页与 Python http.server 的关系

[← 返回 html_demo](../README.md)

你的网页和 Python 之间不是函数调用（页面代码不会直接调用 `http.server` 里的函数），它们只通过 **HTTP 请求**打交道：Python 的 `http.server` 只负责把静态文件发给浏览器。

以 `site2` 为例，运行 `python -m http.server 8080 --bind 127.0.0.1` 时，Python 的当前目录是 `site2`。整个过程如下：

```text
浏览器访问 http://127.0.0.1:8080/
        │
        ├─ GET /              → http.server 返回 site2/index.html
        │
        ├─ GET /style.css     → http.server 返回 site2/style.css
        ├─ GET /script.js     → http.server 返回 site2/script.js
        ├─ GET /favicon.svg   → http.server 返回 site2/favicon.svg
        │
        ▼
浏览器解析 HTML、套用 CSS、执行 script.js
        │
        ├─ 你点击「添加」→ JS 修改 DOM，把数据存进 localStorage
        └─ 你勾选/删除   → 同样是浏览器里的 JS 完成，不再请求 Python
```

几个关键点：

- `index.html` 里的 `<link rel="stylesheet" href="style.css">` 和 `<script src="script.js" defer></script>` 是在让**浏览器**再去请求同目录的 CSS 和 JS。
- `script.js` 里的 `document.querySelector(...)`、`addEventListener(...)`、`localStorage` 都是浏览器提供的功能，和 Python 无关。
- Python 只做了一件事：收到 `GET /xxx`，把 `site2/xxx` 对应的文件内容发回来，并告诉我们文件类型（HTML、CSS、JS、SVG）。
- 所以部署到 Netlify 后不需要 Python，页面功能照常工作。

一句话：**Python 负责“送文件”，浏览器负责“显示和交互”。**
