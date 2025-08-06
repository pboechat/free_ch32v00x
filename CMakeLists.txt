cmake_minimum_required(VERSION 3.22)

project(free_ch32v00x)

if(NOT (CMAKE_C_COMPILER MATCHES "riscv64-unknown-elf-gcc"
        AND CMAKE_CXX_COMPILER MATCHES "riscv64-unknown-elf-g\\+\\+"))
    message(FATAL_ERROR
        "This project must be built with riscv64-unknown-elf-gcc/g++.\n"
        "Configure with -DCMAKE_TOOLCHAIN_FILE=cmake/toolchain_<target>.cmake,\n"
        "or use one of the presets.")
endif()

add_subdirectory(free_ch32v00x)
add_subdirectory(examples)
