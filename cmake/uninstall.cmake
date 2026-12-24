set(MANIFEST "${PROJECT_BINARY_DIR}/install_manifest.txt")

if(EXISTS "${MANIFEST}")
    file(STRINGS "${MANIFEST}" INSTALLED_FILES)

    foreach(FILE_PATH IN LISTS INSTALLED_FILES)
        if(EXISTS "${FILE_PATH}")
            file(REMOVE "${FILE_PATH}")
            message(STATUS "Removed: ${FILE_PATH}")
        endif()
    endforeach()
endif()

include("${CMAKE_CURRENT_LIST_DIR}/uninstall_bashrc.cmake")
