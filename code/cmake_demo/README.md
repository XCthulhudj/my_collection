```CMake
cmake_minimum_required(VERSION 3.20)

project(program LANGUAGES C CXX)

set(CMAKE_BUILD_TYPE Debug)
if(CMAKE_BUILD_TYPE STREQUAL "Debug")
    message(STATUS "Debug")
else()
    message(STATUS "Release")
endif()

message(STATUS ${CMAKE_SOURCE_DIR})
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_SOURCE_DIR}/bin)
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY ${CMAKE_SOURCE_DIR}/lib)
set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY ${CMAKE_SOURCE_DIR}/lib)

add_executable(main
    main.cpp
)

add_library(math SHARED
    src/usr_math.c
)

# include_directories(inc)
target_include_directories(math # PUBLIC： 链接math的main会自动继承这个头文件
    PUBLIC
    inc
)

target_link_libraries(main
    PRIVATE
    math
)

target_compile_definitions(main
    PRIVATE
    DEBUG
)

target_compile_options(main
    PRIVATE
    -Wall
    -O2
)

add_custom_command(TARGET main PRE_BUILD
    COMMAND echo hello
)
```

| CLI                                  | 作用                          |
| ----------------------------------- | --------------------------- |
| `cmake -G "MinGW Makefiles" ..`     | 指定 MinGW Makefiles 生成器并配置工程 |
| `cmake -S . -B build -G "MinGW Makefiles"`  | 指定源码目录、构建目录、生成器 |
| `cmake -G`                          | 查看可用生成器                     |
| `cmake --version`                   | 查看 CMake 版本                 |

| 语法 | 作用 |
| --- | --- |
| `set()` | 定义变量 |
| `list()` | 操作列表 |
| `message()` | 输出信息 |
| `foreach()` | 遍历 |
| `if()` | 条件判断 |
| `option()` | 编译选项 |
|`macro()` | 定义CMake脚本片段 |
| `function()` | 函数 |

| 命令                             | 作用              |
| ------------------------------ | --------------- |
| `target_link_libraries()`      | 链接其他库           |
| `target_include_directories()` | 添加头文件搜索目录       |
| `target_compile_definitions()` | 添加预处理宏定义        |
| `target_compile_options()`     | 添加编译选项          |
| `target_compile_features()`    | 指定 C/C++ 语言特性要求 |
| `target_link_options()`        | 添加链接选项          |
| `target_sources()`             | 为目标添加源文件        |

| 关键字          | 执行时机 | 含义              |
| ------------ | ---- | --------------- |
| `PRE_BUILD`  | 构建前  | 在目标内部其他构建规则执行之前 |
| `PRE_LINK`   | 链接前  | 源文件编译完成后、链接之前   |
| `POST_BUILD` | 构建后  | 目标的所有构建规则执行完成后  |

| 关键字         | 当前 Target | 使用当前 Target 的其他 Target |
| ----------- | --------- | ---------------------- |
| `PRIVATE`   | 生效        | 不传递                    |
| `PUBLIC`    | 生效        | 传递                     |
| `INTERFACE` | 不生效       | 传递                     |

| 场景             | 推荐           |
| -------------- | ------------ |
| 库内部使用的头文件目录    | `PRIVATE`    |
| 库的公开头文件目录      | `PUBLIC`     |
| 库内部使用的第三方库     | `PRIVATE`    |
| 公开头文件依赖的第三方库   | 通常 `PUBLIC`  |
| 只给下游使用者提供的编译配置 | `INTERFACE`  |
| 可执行程序链接普通库     | 通常 `PRIVATE` |

<details>
<summary>示例</summary>

```
Project/
├── CMakeLists.txt
├── include/
│   └── math.h
├── src/
│   ├── math.cpp
│   └── main.cpp
```

我们创建一个数学库 `math`，再创建一个程序 `app` 使用它。

```CMake

cmake_minimum_required(VERSION 3.20)
project(Demo LANGUAGES CXX)

# 创建静态库
add_library(math STATIC
    src/math.cpp
)

# 配置头文件目录
target_include_directories(math
    PUBLIC
        ${CMAKE_CURRENT_SOURCE_DIR}/include
)

# 配置 C++ 标准
target_compile_features(math
    PUBLIC
        cxx_std_17
)

# 配置编译选项
target_compile_options(math
    PRIVATE
        -Wall
        -O2
)

# 创建可执行程序
add_executable(app
    src/main.cpp
)

# 链接数学库
target_link_libraries(app
    PRIVATE
        math
)

```

</details>
