CC = gcc
INC = inc
PROM = bin/main

CCFLAGS = -Wall -I$(INC)

DEPS = $(wildcard $(INC)/*.h)
OBJ = build/main.o build/my_math.o

.PHONY: all clean run

all: $(PROM)

$(PROM): $(OBJ)
	mkdir -p bin
	$(CC) $^ -o $@

build/main.o: main.c $(DEPS)
	mkdir -p build
	$(CC) $(CCFLAGS) -c $< -o $@

build/my_math.o: src/my_math.c $(DEPS)
	mkdir -p build
	$(CC) $(CCFLAGS) -c $< -o $@

clean:
	rm -rf build bin

run: $(PROM)
	./$(PROM)