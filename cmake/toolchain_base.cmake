# system
set(CMAKE_SYSTEM_NAME Generic)
set(CMAKE_SYSTEM_PROCESSOR riscv32)

message(STATUS "FCH32V00X_MARCH = ${FCH32V00X_MARCH}")
message(STATUS "FCH32V00X_MABI = ${FCH32V00X_MABI}")

# compiler/linker
set(_RISCV_HINTS
    "$ENV{RISCV_TOOLCHAIN_PATH}"
    /opt/riscv
    /usr/local
    /usr
)

find_program(
    _RISCV_GCC NAMES riscv64-unknown-elf-gcc
    HINTS  ${_RISCV_HINTS}
    PATH_SUFFIXES bin
)

if (NOT _RISCV_GCC)
    message(FATAL_ERROR 
        "Could not find riscv64-unknown-elf-gcc."
        "Either add it to PATH or set RISCV_TOOLCHAIN_PATH.")
endif()
message(STATUS "Found riscv GCC: ${_RISCV_GCC}")

find_program(
    _RISCV_GXX NAMES riscv64-unknown-elf-g++
    HINTS  ${_RISCV_HINTS}
    PATH_SUFFIXES bin
)

if (NOT _RISCV_GXX)
    message(FATAL_ERROR 
        "Could not find riscv64-unknown-elf-g++."
        "Either add it to PATH or set RISCV_TOOLCHAIN_PATH.")
endif()
message(STATUS "Found riscv GXX: ${_RISCV_GXX}")

execute_process(
    COMMAND "${_RISCV_GCC}" -print-libgcc-file-name
    OUTPUT_VARIABLE _LIBGCC_PATH
    OUTPUT_STRIP_TRAILING_WHITESPACE
)
get_filename_component(_RISCV_GCC_MABI_DIR "${_LIBGCC_PATH}" DIRECTORY)
get_filename_component(_RISCV_GCC_MARCH_DIR "${_RISCV_GCC_MABI_DIR}" DIRECTORY)
get_filename_component(RISCV_GCC_LIB_DIR "${_RISCV_GCC_MARCH_DIR}" DIRECTORY)
message(STATUS "RISCV_GCC_LIB_DIR = ${RISCV_GCC_LIB_DIR}")

execute_process(
    COMMAND "${_RISCV_GCC}" -print-sysroot
    OUTPUT_VARIABLE _RISCV_SYSROOT
    OUTPUT_STRIP_TRAILING_WHITESPACE
)
if(NOT _RISCV_SYSROOT)
    execute_process(
        COMMAND "${_RISCV_GCC}" -print-search-dirs
        OUTPUT_VARIABLE _SEARCH_DIRS
        OUTPUT_STRIP_TRAILING_WHITESPACE
    )
    string(REGEX MATCH "libraries: =([^ \n]+)" _MATCH "${_SEARCH_DIRS}")
    if(_MATCH)
        set(_LIB_ROOT "${CMAKE_MATCH_1}")
        string(REGEX REPLACE "/lib/gcc/[^/]+/[^/]+$" "" _RISCV_SYSROOT "${_LIB_ROOT}")
    endif()
endif()

if(NOT _RISCV_SYSROOT)
    get_filename_component(_BIN_DIR "${_RISCV_GCC}" DIRECTORY)
    get_filename_component(_TOOLCHAIN_PREFIX "${_BIN_DIR}" DIRECTORY)
    set(_RISCV_SYSROOT "${_TOOLCHAIN_PREFIX}/riscv64-unknown-elf")
endif()

if(NOT PICOLIBC_INCLUDE_DIR OR NOT PICOLIBC_LIB_DIR)
	set(_POSSIBLE_INCLUDE_PATHS
		"${_RISCV_SYSROOT}/include"
		"${_RISCV_SYSROOT}/riscv64-unknown-elf/include"
		"/usr/lib/picolibc/riscv64-unknown-elf/include"
	)

	set(_POSSIBLE_LIB_PATHS
		"${_RISCV_SYSROOT}/lib"
		"${_RISCV_SYSROOT}/riscv64-unknown-elf/lib"
		"/usr/lib/picolibc/riscv64-unknown-elf/lib"
	)

	find_path(
		PICOLIBC_INCLUDE_DIR
		NAMES picolibc.h
		PATHS ${_POSSIBLE_INCLUDE_PATHS}
		NO_DEFAULT_PATH
	)

	find_library(
		_PICOLIBC
		NAMES c
		PATHS ${_POSSIBLE_LIB_PATHS}
		NO_DEFAULT_PATH
	)

	if(_PICOLIBC)
		get_filename_component(PICOLIBC_LIB_DIR "${_PICOLIBC}" DIRECTORY)
	endif()
endif()

if(NOT PICOLIBC_INCLUDE_DIR OR NOT PICOLIBC_LIB_DIR)
	message(FATAL_ERROR
			"Picolibc include and/or library directories not found.\n"
			"  PICOLIBC_INCLUDE_DIR = ${PICOLIBC_INCLUDE_DIR}"
			"  PICOLIBC_LIB_DIR = ${PICOLIBC_LIB_DIR}"
			"If your toolchain installs picolibc elsewhere, set these variables\n"
			"before calling this snippet or cache them on the CMake command line:\n"
			"  -DPICOLIBC_INCLUDE_DIR=/path/to/picolibc/include -DPICOLIBC_LIB_DIR=/path/to/picolibc/lib")
endif()

message(STATUS "PICOLIBC_INCLUDE_DIR = ${PICOLIBC_INCLUDE_DIR}")
message(STATUS "PICOLIBC_LIB_DIR = ${PICOLIBC_LIB_DIR}")

set(COMPILER_FLAGS "-Os -march=${FCH32V00X_MARCH} -mabi=${FCH32V00X_MABI} -ffreestanding -flto -ffunction-sections -fdata-sections -fomit-frame-pointer -nostartfiles -nodefaultlibs -nostdlib -I${PICOLIBC_INCLUDE_DIR}")
set(LINKER_FLAGS "-Wl,-Bstatic,-T${CMAKE_SOURCE_DIR}/free_ch32v00x/ld/ch32v003.ld,-L${PICOLIBC_LIB_DIR}/${FCH32V00X_MARCH}/${FCH32V00X_MABI},-L${RISCV_GCC_LIB_DIR}/${FCH32V00X_MARCH}/${FCH32V00X_MABI},--gc-sections")

set(CMAKE_C_COMPILER ${_RISCV_GCC})
set(CMAKE_CXX_COMPILER ${_RISCV_GXX})
set(CMAKE_ASM_COMPILER ${CMAKE_C_COMPILER})
set(CMAKE_C_FLAGS_INIT "${COMPILER_FLAGS}")
set(CMAKE_CXX_FLAGS_INIT "${COMPILER_FLAGS}")
set(CMAKE_ASM_FLAGS_INIT "${COMPILER_FLAGS}")
set(CMAKE_EXE_LINKER_FLAGS_INIT "${LINKER_FLAGS}")
# force cmake to try to compile a static library (instead of an executable), so it ignores the linker
set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)

# install
set(CMAKE_INSTALL_BINDIR bin)
set(CMAKE_INSTALL_LIBDIR lib)
set(CMAKE_INSTALL_INCLUDEDIR include)