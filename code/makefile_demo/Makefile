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