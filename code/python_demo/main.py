"""python_demo 入口：演示包导入、数学函数与 TCP 回显。"""

from package import echo_roundtrip, usr_mul, usr_sub, usr_sum


def main() -> None:
    print(f"usr_sum(1, 2) = {usr_sum(1, 2)}")
    print(f"usr_sub(5, 2) = {usr_sub(5, 2)}")
    print(f"usr_mul(3, 4) = {usr_mul(3, 4)}")
    print(f"tcp echo: {echo_roundtrip(b'hello tcp').decode()}")


if __name__ == "__main__":
    main()
