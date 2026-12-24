# 古いブロックを削除してから登録し直す（再インストールで内容が更新される）
include("${CMAKE_CURRENT_LIST_DIR}/uninstall_bashrc.cmake")

set(BASHRC "$ENV{HOME}/.bashrc")
set(BEGIN_MARKER "# >>> SFM BEGIN >>>")
set(END_MARKER "# <<< SFM END <<<")

# --prefix を反映した実行ファイルの絶対パス
get_filename_component(SFM_EXE "${CMAKE_INSTALL_PREFIX}/${SFM_BINDIR}/sfilemanager" ABSOLUTE)

set(SFM_TEMPLATE [=[
sfm() {
    local dir
    dir="$('@SFM_EXE@' "$@")" || return
    if [ -n "$dir" ]; then
        cd -- "$dir"
    fi
}
]=])
string(CONFIGURE "${SFM_TEMPLATE}" SFM_FUNCTION @ONLY)

file(APPEND "${BASHRC}" "\n${BEGIN_MARKER}\n${SFM_FUNCTION}${END_MARKER}\n")
message(STATUS "sfm registered in ${BASHRC}")