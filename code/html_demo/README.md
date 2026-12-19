# html_demo

最小静态页面示例，配合 [HTML 笔记](../../notes/Programming-Language/html/README.md) 使用。

## 目录结构

```
html_demo/
└── site/
    └── index.html    # 单文件示例：标签层级、段落与行内元素、语义化容器
```

## 示例内容

- 标题层级 `<h1>`~`<h6>`（含各自样式）。
- 段落 `<p>` 与行内元素 `<span>`、`<strong>`、`<em>`、`<code>`、`<a>`。
- 语义化容器 `<article>`、`<section>`、`<header>`。
- 样式直接写在 `<head>` 的 `<style>` 中，不依赖外部文件。

## 运行

页面是纯静态文件，直接用浏览器打开即可，不需要构建工具：

```powershell
start code\html_demo\site\index.html
```

> 页面里的 `<code>` 标签用于展示标签名本身，因此源文件中写作 `&lt;h1&gt;` 这类实体；浏览器渲染后显示为 `<h1>`。
