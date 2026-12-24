cmake_minimum_required(VERSION 3.20)
project(termlorer LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

include(FetchContent)
include(GNUInstallDirs)

# termbox2 (header only)
FetchContent_Declare(
    termbox2
    GIT_REPOSITORY https://github.com/termbox/termbox2.git
    GIT_TAG v2.7.0
)
FetchContent_MakeAvailable(termbox2)

# 上流が termbox2 ターゲットを定義しても衝突しない名前にする
add_library(termlorer_termbox2 INTERFACE)
target_include_directories(termlorer_termbox2 INTERFACE ${termbox2_SOURCE_DIR})
target_compile_definitions(termlorer_termbox2 INTERFACE _DEFAULT_SOURCE _XOPEN_SOURCE=700)

add_executable(termlorer
    src/main.cpp
)
target_link_libraries(termlorer PRIVATE termlorer_termbox2)

install(TARGETS termlorer RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})

# Register tmlr function in .bashrc
install(CODE "set(TMLR_BINDIR \"${CMAKE_INSTALL_BINDIR}\")")
install(CODE "set(TMLR_EXE_NAME \"$<TARGET_FILE_NAME:termlorer>\")")
install(SCRIPT "${PROJECT_SOURCE_DIR}/cmake/install_bashrc.cmake")

# Uninstall target
add_custom_target(uninstall
    COMMAND ${CMAKE_COMMAND}
        -DPROJECT_BINARY_DIR=${PROJECT_BINARY_DIR}
        -P ${PROJECT_SOURCE_DIR}/cmake/uninstall.cmake
    VERBATIM
)