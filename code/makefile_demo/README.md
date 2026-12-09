
```Makefile
# 基于windows环境，使用 mingw32-make，而不是 Make

CXX = g++
CC = gcc
INC = inc
PROM = bin/main.exe

CCFLAGS = -Wall -I $(INC)

DEPS = $(wildcard $(INC)/*.h) #wildcard对其展开成实际的头文件列表，直接用 DEPS=$(INC)*.h则不会
OBJ = build/main.o build/usr_math.o

# Make执行逻辑：Make会先检查目标文件是否存在，然后再决定要不要执行
# 如果不加伪目标的话：若存在all文件，Make发现存在这个文件因此直接不执行了
# .PHONY告诉Make， all clean run都是动作名称，不是需要生成的文件

.PHONY: all clean run

all: $(PROM)

$(PROM): $(OBJ) # 冒号前面是当前规则的目标文件，$@是$(PROM)
	if not exist bin mkdir bin
	$(CC) $^ -o $@

build/main.o: main.c $(DEPS) # 冒号后面是依赖文件，main.cpp是第一个依赖文件，$<是main.cpp，$^是main.cpp、$(DEPS)
	if not exist build mkdir build
	$(CC) $(CCFLAGS) -c $< -o $@

build/usr_math.o: src/usr_math.c $(DEPS)
	if not exist build mkdir build
	$(CC) $(CCFLAGS) -c $< -o $@

clean: # Make clean
	if exist build rmdir /s /q build
	if exist bin rmdir /s /q bin

run: $(PROM) # Make run
	.\$(PROM)

```

| 符号       | 含义                       | 示例                |
| -------- | --------------------------- | ------------------- |
| `=`      | 定义变量                        | `CC = gcc`          |
| `$(变量名)` | 引用变量                        | `$(CC)`             |
| `:`      | 分隔目标和依赖文件                   | `main.o: main.c`    |
| `%`      | 模式规则中的通配符                   | `%.o: %.c`          |
| `*`      | 文件名通配符                      | `src/*.c`           |
| `$@`     | 当前规则的目标文件                   | `build/main.o`      |
| `$<`     | 第一个依赖文件                     | `main.c`            |
| `$^`     | 所有依赖文件（去重）                  | `main.c usr_math.c` |
| `$?`     | 比目标文件更新的依赖文件                | `main.c`            |

| 函数&关键字         | 含义            | 示例                           |
| ---------- | ------------- | ---------------------------- |
| `wildcard` | 获取符合模式的文件列表   | `$(wildcard $(INC)/*.h)`     |
| `wildcard` | 将匹配结果展开成实际文件名 | `DEPS = $(wildcard inc/*.h)` |
| `PHONY`    | 声明伪目标         | `.PHONY: all clean run`      |

| GCC 编译参数   | 含义        |
| ------------- | --------- |
| `-Wall`       | <span style="color: red;">开启常见警告</span>    |
| `-I`      | 添加头文件搜索目录 |
| `-c`          | 只编译，不链接   |
| `-o` | 指定输出文件名称、只链接、编译并链接  |
| `-g`          | 生成调试信息    |
| `-O0`         | 不进行优化     |
| `-O2`         | 开启较高级别优化  |
