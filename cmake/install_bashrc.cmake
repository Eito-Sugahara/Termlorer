# 古いブロックを削除してから登録し直す（再インストールで内容が更新される）
include("${CMAKE_CURRENT_LIST_DIR}/uninstall_bashrc.cmake")

set(BASHRC "$ENV{HOME}/.bashrc")
set(BEGIN_MARKER "# >>> TEX BEGIN >>>")
set(END_MARKER "# <<< TEX END <<<")

# --prefix を反映した実行ファイルの絶対パス（TeX の tex コマンドと混同しない）
get_filename_component(TEX_EXE "${CMAKE_INSTALL_PREFIX}/${TEX_BINDIR}/tex" ABSOLUTE)

set(SFM_TEMPLATE [=[
sfm() {
    local dir
    dir="$('@TEX_EXE@' "$@")" || return
    if [ -n "$dir" ]; then
        cd -- "$dir"
    fi
}
]=])
string(CONFIGURE "${SFM_TEMPLATE}" SFM_FUNCTION @ONLY)

file(APPEND "${BASHRC}" "\n${BEGIN_MARKER}\n${SFM_FUNCTION}${END_MARKER}\n")
message(STATUS "sfm registered in ${BASHRC}")