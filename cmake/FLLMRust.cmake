# SPDX-License-Identifier: GPL-2.0-or-later
# rustc is invoked directly, so it cannot infer the target from a CMake toolchain.
set(FLLM_RUST_TARGET "" CACHE STRING "Rust target triple (empty for native builds)")
set(FLLM_RUST_LINKER "" CACHE FILEPATH "Target compiler driver for Rust executables")
set(FLLM_RUST_FLAGS)
if(CMAKE_CROSSCOMPILING AND CMAKE_SYSTEM_NAME STREQUAL "Linux"
   AND CMAKE_SYSTEM_PROCESSOR MATCHES "^riscv64" AND NOT FLLM_RUST_TARGET)
    set(FLLM_RUST_TARGET riscv64gc-unknown-linux-gnu)
endif()
if(FLLM_RUST_TARGET)
    list(APPEND FLLM_RUST_FLAGS --target "${FLLM_RUST_TARGET}")
    if(CMAKE_CROSSCOMPILING AND NOT FLLM_RUST_LINKER)
        set(FLLM_RUST_LINKER "${CMAKE_C_COMPILER}")
    endif()
endif()
if(FLLM_RUST_LINKER)
    list(APPEND FLLM_RUST_FLAGS -C "linker=${FLLM_RUST_LINKER}" -C linker-flavor=gcc)
endif()
