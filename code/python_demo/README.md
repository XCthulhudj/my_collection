# python_demo

Python 包结构与标准库示例，配合 [Python 笔记](../../notes/Programming-Language/python/README.md) 使用。

## 目录结构

```
python_demo/
├── main.py                  # 入口：导入 package 并运行示例
└── package/
    ├── __init__.py          # 导出 usr_sum / usr_sub / usr_mul / echo_roundtrip
    ├── usr_math.py          # 基础四则运算
    └── usr_tcp.py           # 最小 TCP 回显（socket + threading）
```

## 示例内容

- `usr_sum(a, b)`、`usr_sub(a, b)`、`usr_mul(a, b)`：整型加减乘，对应 C 示例里的 `usr_math` 命名习惯。
- `echo_roundtrip(message=b"hello tcp")`：在本机 `127.0.0.1` 上用系统分配的临时端口起一个回显线程，发送 `message` 并把收到的响应返回；用完即关闭监听套接字，适合一次性演示。
- `start_echo_server(host, port)` / `tcp_echo_client(host, port, message)`：拆开的服务端与客户端，便于单独调试。

## 运行

在仓库根目录执行（使用项目指定的虚拟环境）：

```powershell
.venv\Scripts\python.exe code\python_demo\main.py
```

预期输出：

```
usr_sum(1, 2) = 3
usr_sub(5, 2) = 3
usr_mul(3, 4) = 12
tcp echo: hello tcp
```

> `main.py` 直接 `from package import ...`，因此需确保 `code\python_demo` 在 `sys.path` 中：按上面的方式直接运行脚本时，脚本所在目录会自动进入 `sys.path`，无需额外配置。
