"""最小 TCP 回显示例：服务端把收到的字节原样发回。"""

import socket
import threading


def _serve_once(conn: socket.socket) -> None:
    """处理一次连接：收到什么就回什么，随后关闭连接。"""
    with conn:
        while True:
            data = conn.recv(4096)
            if not data:
                break
            conn.sendall(data)


def start_echo_server(
    host: str = "127.0.0.1", port: int = 0
) -> tuple[socket.socket, int, threading.Thread]:
    """启动回显服务端，返回 (监听套接字, 实际端口, 服务线程)。

    port=0 表示由系统分配空闲端口，适合本地演示。
    """
    srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    srv.bind((host, port))
    srv.listen(8)
    actual_port = srv.getsockname()[1]

    def loop() -> None:
        try:
            while True:
                conn, _ = srv.accept()
                threading.Thread(target=_serve_once, args=(conn,), daemon=True).start()
        except OSError:
            # 套接字关闭后 accept 会抛异常，此时正常退出
            pass

    thread = threading.Thread(target=loop, daemon=True)
    thread.start()
    return srv, actual_port, thread


def tcp_echo_client(
    host: str, port: int, message: bytes, timeout: float = 5.0
) -> bytes:
    """向回显服务端发送 message，并返回收到的响应。"""
    with socket.create_connection((host, port), timeout=timeout) as sock:
        sock.sendall(message)
        return sock.recv(4096)


def echo_roundtrip(message: bytes = b"hello tcp") -> bytes:
    """一次性演示：起服务端、发消息、收响应、关服务端。"""
    srv, port, _ = start_echo_server()
    try:
        return tcp_echo_client("127.0.0.1", port, message)
    finally:
        srv.close()
