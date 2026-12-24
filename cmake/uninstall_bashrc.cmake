include("${CMAKE_CURRENT_LIST_DIR}/target_user.cmake")

if(NOT EXISTS "${BASHRC}")
    return()
endif()

file(READ "${BASHRC}" CONTENT)
set(REMOVED FALSE)

# 旧名称（SFM / TEX）のブロックや重複登録もすべて削除する
foreach(NAME TMLR SFM TEX)
    set(BEGIN_MARKER "# >>> ${NAME} BEGIN >>>")
    set(END_MARKER "# <<< ${NAME} END <<<")

    while(TRUE)
        string(FIND "${CONTENT}" "${BEGIN_MARKER}" BEGIN_POS)
        if(BEGIN_POS EQUAL -1)
            break()
        endif()

        string(SUBSTRING "${CONTENT}" 0 ${BEGIN_POS} BEFORE)
        string(SUBSTRING "${CONTENT}" ${BEGIN_POS} -1 REST)
        string(FIND "${REST}" "${END_MARKER}" END_POS)
        if(END_POS EQUAL -1)
            break()
        endif()

        string(LENGTH "${END_MARKER}" END_LENGTH)
        math(EXPR END_POS "${END_POS} + ${END_LENGTH}")
        string(SUBSTRING "${REST}" ${END_POS} -1 AFTER)

        # 登録時に足した前後の改行も取り除く（空行が増えないように）
        string(REGEX REPLACE "\n\n$" "\n" BEFORE "${BEFORE}")
        string(REGEX REPLACE "^\n" "" AFTER "${AFTER}")
        set(CONTENT "${BEFORE}${AFTER}")
        set(REMOVED TRUE)
    endwhile()
endforeach()

if(REMOVED)
    file(WRITE "${BASHRC}" "${CONTENT}")
    message(STATUS "Old blocks removed from ${BASHRC}")
endif()
