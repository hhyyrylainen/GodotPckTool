include(CheckIPOSupported)

add_library(pck
  pck/PckFile.h pck/PckFile.cpp
  PckTool.h PckTool.cpp
  FileFilter.h FileFilter.cpp
  "${PROJECT_BINARY_DIR}/Include.h" Define.h
  )

target_link_libraries(pck PUBLIC)
target_link_libraries(pck PRIVATE md5)

set_target_properties(pck PROPERTIES
  CXX_STANDARD 17
  CXX_EXTENSIONS OFF
  )


add_executable(godotpcktool main.cpp)

target_link_libraries(godotpcktool PRIVATE pck)

# Static standard lib
target_link_libraries(godotpcktool PRIVATE -static-libgcc -static-libstdc++)

# Fully static executable
if(CMAKE_SYSTEM_NAME STREQUAL "Windows")
  target_link_libraries(godotpcktool PRIVATE -static)
endif()

if(NOT WIN32)
  if(CMAKE_CXX_COMPILER_ID STREQUAL "GNU" AND CMAKE_CXX_COMPILER_VERSION VERSION_LESS 12.1)
    # GCC before 12.1 doesn't accept -fuse-ld=mold, so point it at mold's
    # directory containing an "ld" symlink to mold instead
    find_program(MOLD_EXECUTABLE mold REQUIRED)
    get_filename_component(MOLD_BIN_DIR "${MOLD_EXECUTABLE}" DIRECTORY)
    get_filename_component(MOLD_LIBEXEC_DIR "${MOLD_BIN_DIR}/../libexec/mold" ABSOLUTE)
    set(MOLD_LINK_FLAG "-B${MOLD_LIBEXEC_DIR}")
  else()
    set(MOLD_LINK_FLAG "-fuse-ld=mold")
  endif()

  set_target_properties(godotpcktool PROPERTIES LINK_FLAGS_RELEASE "-s ${MOLD_LINK_FLAG}")
else()
  set_target_properties(godotpcktool PROPERTIES LINK_FLAGS_RELEASE "-s")
endif()

set_target_properties(godotpcktool PROPERTIES
  CXX_STANDARD 17
  CXX_EXTENSIONS OFF
  )

check_ipo_supported(RESULT result)
if(result)
  set_target_properties(godotpcktool PROPERTIES INTERPROCEDURAL_OPTIMIZATION TRUE)
endif()

install(TARGETS godotpcktool)
