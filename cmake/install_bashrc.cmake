# 古いブロックを削除してから登録し直す（再インストールで内容が更新される）
include("${CMAKE_CURRENT_LIST_DIR}/uninstall_bashrc.cmake")

set(BASHRC "$ENV{HOME}/.bashrc")
set(BEGIN_MARKER "# >>> TMLR BEGIN >>>")
set(END_MARKER "# <<< TMLR END <<<")

# --prefix を反映した実行ファイルの絶対パス
get_filename_component(TMLR_EXE "${CMAKE_INSTALL_PREFIX}/${TMLR_BINDIR}/termlorer" ABSOLUTE)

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

file(APPEND "${BASHRC}" "\n${BEGIN_MARKER}\n${TMLR_FUNCTION}${END_MARKER}\n")
message(STATUS "tmlr registered in ${BASHRC}")