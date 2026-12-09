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
