# 古いブロックを削除してから登録し直す（再インストールで内容が更新される）
include("${CMAKE_CURRENT_LIST_DIR}/uninstall_bashrc.cmake")

set(BEGIN_MARKER "# >>> TMLR BEGIN >>>")
set(END_MARKER "# <<< TMLR END <<<")

# --prefix を反映した実行ファイルの絶対パス
get_filename_component(TMLR_EXE "${CMAKE_INSTALL_PREFIX}/${TMLR_BINDIR}/${TMLR_EXE_NAME}" ABSOLUTE)

set(TMLR_TEMPLATE [=[
tmlr() {
    local dir
    dir="$('@TMLR_EXE@' "$@")" || return
    if [ -n "$dir" ]; then
        cd -- "$dir"
    fi
}
]=])
string(CONFIGURE "${TMLR_TEMPLATE}" TMLR_FUNCTION @ONLY)

if(TARGET_HOME AND CMAKE_INSTALL_PREFIX MATCHES "^/root(/|$)" AND NOT TARGET_USER STREQUAL "")
    message(FATAL_ERROR "/root 以下は ${TARGET_USER} から実行できません。--prefix を付けずに実行してください。")
endif()

set(IS_NEW FALSE)
if(NOT EXISTS "${BASHRC}")
    set(IS_NEW TRUE)
endif()

file(APPEND "${BASHRC}" "\n${BEGIN_MARKER}\n${TMLR_FUNCTION}${END_MARKER}\n")
message(STATUS "tmlr registered in ${BASHRC}")

# root が新規作成した場合は所有者を通常ユーザーにする
if(IS_NEW AND NOT TARGET_USER STREQUAL "")
    execute_process(COMMAND chown "${TARGET_USER}:" "${BASHRC}")
endif()
