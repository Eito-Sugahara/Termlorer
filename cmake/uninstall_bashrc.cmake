include("${CMAKE_CURRENT_LIST_DIR}/target_user.cmake")
set(BEGIN_MARKER "# >>> TMLR BEGIN >>>")
set(END_MARKER "# <<< TMLR END <<<")

if(NOT EXISTS "${BASHRC}")
    return()
endif()

file(READ "${BASHRC}" CONTENT)
string(FIND "${CONTENT}" "${BEGIN_MARKER}" BEGIN_POS)
string(FIND "${CONTENT}" "${END_MARKER}" END_POS)

if(BEGIN_POS EQUAL -1 OR END_POS LESS BEGIN_POS)
    return()
endif()

string(LENGTH "${END_MARKER}" END_LENGTH)
math(EXPR END_POS "${END_POS} + ${END_LENGTH}")
string(SUBSTRING "${CONTENT}" 0 ${BEGIN_POS} BEFORE)
string(SUBSTRING "${CONTENT}" ${END_POS} -1 AFTER)

# 登録時に足した前後の改行も取り除く（空行が増えないように）
string(REGEX REPLACE "\n\n$" "\n" BEFORE "${BEFORE}")
string(REGEX REPLACE "^\n" "" AFTER "${AFTER}")

file(WRITE "${BASHRC}" "${BEFORE}${AFTER}")
message(STATUS "TMLR block removed from ${BASHRC}")