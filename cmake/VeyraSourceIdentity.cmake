# Writes the source commit the build was made from into a header for the
# startup log. Runs on every build (see veyra_source_identity in CMakeLists.txt)
# and rewrites the header only when the identity changed, so an unchanged tree
# does not recompile its users. A source archive without Git reports "unknown".
#   cmake -DSOURCE_DIR=<repo> -DOUTPUT=<header> -P VeyraSourceIdentity.cmake
set(commit "unknown")
set(dirty "")
find_package(Git QUIET)
if(GIT_FOUND)
  execute_process(COMMAND "${GIT_EXECUTABLE}" -C "${SOURCE_DIR}" rev-parse --short=12 HEAD
                  OUTPUT_VARIABLE head RESULT_VARIABLE headResult ERROR_QUIET OUTPUT_STRIP_TRAILING_WHITESPACE)
  if(headResult EQUAL 0 AND head)
    set(commit "${head}")
    execute_process(COMMAND "${GIT_EXECUTABLE}" -C "${SOURCE_DIR}" status --porcelain --untracked-files=no
                    OUTPUT_VARIABLE changes RESULT_VARIABLE statusResult ERROR_QUIET)
    if(statusResult EQUAL 0 AND NOT changes STREQUAL "")
      set(dirty "-dirty")
    endif()
  endif()
endif()
set(content "#pragma once\n#define VEYRA_SOURCE_COMMIT \"${commit}${dirty}\"\n")
if(EXISTS "${OUTPUT}")
  file(READ "${OUTPUT}" previous)
endif()
if(NOT previous STREQUAL content)
  file(WRITE "${OUTPUT}" "${content}")
endif()
