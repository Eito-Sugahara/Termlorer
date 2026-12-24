# 登録先の .bashrc を決める（root で実行した場合は通常ユーザーを対象にする）
set(TARGET_HOME "$ENV{HOME}")
set(TARGET_USER "")

execute_process(COMMAND id -u OUTPUT_VARIABLE CURRENT_UID OUTPUT_STRIP_TRAILING_WHITESPACE)

if(CURRENT_UID STREQUAL "0")
    # 優先順位: TMLR_USER（手動指定） > sudo > doas
    foreach(VAR TMLR_USER SUDO_USER DOAS_USER)
        if(NOT "$ENV{${VAR}}" STREQUAL "" AND NOT "$ENV{${VAR}}" STREQUAL "root")
            set(TARGET_USER "$ENV{${VAR}}")
            break()
        endif()
    endforeach()

    file(STRINGS /etc/passwd PASSWD_LINES)
    set(ENTRY "^([^:]*):[^:]*:([0-9]+):[0-9]+:[^:]*:([^:]*):([^:]*)$")

    # root で直接ログインしている場合は、/home を持つ通常ユーザーを探す
    if(TARGET_USER STREQUAL "")
        set(CANDIDATES "")
        foreach(LINE IN LISTS PASSWD_LINES)
            if(LINE MATCHES "${ENTRY}")
                set(NAME "${CMAKE_MATCH_1}")
                set(USER_ID "${CMAKE_MATCH_2}")
                set(DIR "${CMAKE_MATCH_3}")
                set(LOGIN_SHELL "${CMAKE_MATCH_4}")
                if(USER_ID GREATER_EQUAL 1000 AND DIR MATCHES "^/home/"
                        AND LOGIN_SHELL MATCHES "sh$" AND NOT LOGIN_SHELL MATCHES "nologin")
                    list(APPEND CANDIDATES "${NAME}")
                endif()
            endif()
        endforeach()

        list(LENGTH CANDIDATES COUNT)
        if(NOT COUNT EQUAL 1)
            message(FATAL_ERROR
                "登録先ユーザーを特定できません（候補: ${CANDIDATES}）。\n"
                "TMLR_USER=ユーザー名 を付けて実行してください。")
        endif()
        set(TARGET_USER "${CANDIDATES}")
    endif()

    set(TARGET_HOME "")
    foreach(LINE IN LISTS PASSWD_LINES)
        if(LINE MATCHES "${ENTRY}" AND CMAKE_MATCH_1 STREQUAL TARGET_USER)
            set(TARGET_HOME "${CMAKE_MATCH_3}")
        endif()
    endforeach()
    if(TARGET_HOME STREQUAL "")
        message(FATAL_ERROR "ユーザーが見つかりません: ${TARGET_USER}")
    endif()
endif()

set(BASHRC "${TARGET_HOME}/.bashrc")
