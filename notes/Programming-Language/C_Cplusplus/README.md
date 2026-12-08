# <div align="center">C</div>

> [语法](#1-语法)

> [官方库](#2-官方库)<br>
> > [`<stdlib.h>`](#1-stdlibh)<br>
> > [`<stdio.h>`](#3)<br>
> > [`<string.h>`](#3)<br>
> > [`<stdarg.h>`](#3)<br>
> > [`<math.h>`](#3)<br>

## 1. 语法



## 2. 官方库

### 1. <b id="c21">`<stdlib.h>`</b>

| 函数 | 用途 |
| --- | --- |
| [strtol](#strtol) | 将字符串转换为长整型 |

#### [strtol()](#c21)

```c
long int strtol(const char *nptr, char **endptr, int base);
```
> | 参数       | 含义                     |
> | -------- | ---------------------- |
> | `nptr`   | 要转换的字符串                |
> | `endptr` | 返回未转换部分的起始地址           |
> | `base`   | 进制，范围为 2～36，传 0 表示自动识别 |

```c
// 示例
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    char str[] = "12345";
    /*
    str: 待转换字符串
    NULL: 不关心剩余字符串
    10: 按照十进制转换
    */
    long int num = strtol(str, NULL, 10);

    printf("%ld\n", num);

    return 0;
}
```

---

# <div align="center">C++</div>

> [语法](#1)<br>

> [官方库](#2)<br>

## <a id="1">1. 语法</a>

## <a id="2">2. 官方库</a>