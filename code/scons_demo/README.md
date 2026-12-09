```py
# SConstruct
import os

'''
Environment()    # 创建构建环境
Append()         # 配置编译参数
SConscript()     # 调用子构建脚本
Import()         # 接收其他脚本传递的变量
Return()         # 返回构建目标
Default()        # 设置默认构建目标
Clean()          # 清理指定文件夹
Program()        # 定义编译任务
'''

os.makedirs('build', exist_ok=True) # 创建构建目录
os.makedirs('bin', exist_ok=True) # exist_ok=True是已存在目录不报错

SConsignFile('build/.sconsign') # 指定 SCons 状态数据库的位置(.sconsign.dblite)

env = Environment( # 创建构造环境
    tools=['mingw'], # 让SCons加载MinGW工具配置
    CC='gcc', # 指定C编译器
    CXX='g++' #指定C++编译器
)

inc_paths = [
    '#inc' # 保证根目录是SConstruct文件所在的目录(SCons工程可能从不同目录启动构建，#inc可以避免相对路径随当前工作目录变化)
]

defines = [
    'DEBUG'
]

env.Append( # 追加配置编译参数
    CPPPATH=inc_paths, # 头文件路径
    CPPDEFINES=defines, # 宏
    CXXFLAGS=['-std=c++17', '-Wall'], # C++ 编译器专用参数
    CCFLAGS=['-O2'] # C 和 C++ 编译器共用的编译参数
)

program = env.SConscript(
    'SConscript', # 指定要执行的子构建脚本
    variant_dir='build', # 指定该子脚本对应的构建目录
    duplicate=0, # 不复制源文件
    exports='env' # 将主脚本中的 env 传递给子脚本
)

'''
scons -c
'''
clear = env.Clean('build', 'bin')

print("CC is: ", env['CC']) # GNU: gcc      MSVC: cl
print("CXX is: ", env['CXX']) # GNU: g++    MSVC: $CC

'''
scons install
'''
installed_program = env.Install('bin', program) # Install(): 定义文件复制任务
env.Alias('install', installed_program) # Alias(): 给任务起一个命令名字

'''
scons
'''
Default(program)

```

| 常用函数               | 作用                  |
| ---------------- | ------------------- |
| `Environment()`  | 创建构建环境              |
| `SConsignFile()` | 指定 SCons 构建状态数据库的位置 |
| `Append()`       | 向构建环境追加编译配置         |
| `SConscript()`   | 调用子构建脚本             |
| `Import()`       | 从父构建脚本接收传递的变量       |
| `Return()`       | 向父构建脚本返回变量或构建目标     |
| `Default()`      | 设置默认构建目标            |
| `Clean()`        | 声明执行清理时需要删除的文件或目录   |
| `Program()`      | 定义可执行文件构建任务         |
| `Install()`      | 定义文件复制任务            |
| `Alias()`        | 创建自定义构建目标名称         |

| 常用参数            | 作用           | 示例                    |
| ------------- | ------------ | --------------------- |
| `tools`       | 指定加载的编译工具    | `tools=['mingw']`     |
| `exports`     | 向子脚本传递变量     | `exports='env'`       |
| `variant_dir` | 指定构建输出目录     | `variant_dir='build'` |
| `duplicate`   | 是否复制源文件到构建目录 | `duplicate=0`         |
| `target`      | 指定构建目标       | `'main.exe'`          |
| `source`      | 指定源文件        | `['main.cpp']`        |

| 构建环境常用配置变量           | 作用           | 示例               |
| ------------ | ------------ | ---------------- |
| `CC`         | C 编译器        | `gcc`            |
| `CXX`        | C++ 编译器      | `g++`            |
| `CPPPATH`    | 头文件搜索路径      | `['#inc']`       |
| `CPPDEFINES` | 预处理宏定义       | `['DEBUG']`      |
| `CCFLAGS`    | C/C++ 共用编译参数 | `['-O2']`        |
| `CFLAGS`     | C 专用编译参数     | `['-Wall']`      |
| `CXXFLAGS`   | C++ 专用编译参数   | `['-std=c++17']` |
| `LINKFLAGS`  | 链接参数         | `['-static']`    |
