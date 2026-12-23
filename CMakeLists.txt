cmake_minimum_required(VERSION 3.21)
project(tex)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

include(FetchContent)

#ftxui
FetchContent_Declare(
    termbox2
    GIT_REPISITORY https://github.com/termbox/termbox2.git
    GIT_TAG v2.7.0
)

FetchContent_MakeAvailable(termbox2)

add_library(termbox2 INTERFAC)
target_include_directories(termbox2 INTERFACE ${termbox2_SOURCE_DIR})
target_compile_definitions(termbox2 INTERFACE _DEFAULT_SOURCE _XOPEN_SOURCE)


add_executable(tex
    src/main.cpp
)

target_link_libraries(tex PRIVATE termbox2)
