# Apply a patch to the current source tree unless it is already applied.
#
# FetchContent can re-run a dependency's patch step on a tree that is already
# patched, which makes a plain `patch` call fail. Call with:
#   cmake -DPATCH_FILE=<file> -P apply_patch_once.cmake
# from the dependency's source directory.

if(NOT PATCH_FILE)
    message(FATAL_ERROR "PATCH_FILE is required")
endif()

find_package(Git REQUIRED QUIET)

execute_process(
        COMMAND "${GIT_EXECUTABLE}" apply --reverse --check "${PATCH_FILE}"
        RESULT_VARIABLE already_applied
        OUTPUT_QUIET
        ERROR_QUIET
)
if(already_applied EQUAL 0)
    message(STATUS "Patch already applied: ${PATCH_FILE}")
    return()
endif()

execute_process(
        COMMAND "${GIT_EXECUTABLE}" apply --whitespace=nowarn "${PATCH_FILE}"
        RESULT_VARIABLE apply_result
)
if(NOT apply_result EQUAL 0)
    message(FATAL_ERROR "Failed to apply patch: ${PATCH_FILE}")
endif()
