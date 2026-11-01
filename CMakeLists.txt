cmake_minimum_required(VERSION 3.21)
project(tex)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

include(FetchContent)

#ftxui
FetchContent_Declare(
    ftxui
    GIT_REPISITORY https://github.com/ArthurSonzogni/FTXUI.git
    GIT_TAG v7.0.3
)

set(FTXUI_BUILD_EXAMPLES OFF CACHE INTERNAL "")
set(FTXUI_BUILD_TESTS    OFF CACHE INTERNAL "")
set(FTXUI_BUILD_DOCS     OFF CACHE INTERNAL "")

FetchContent_MakeAvailable(ftxui)

add_executable(tex
    src/main.cpp
)

target_link_libraries(tex PRIVATE
    ftxui::component
    ftxui::dom
    ftxui::screen
)
