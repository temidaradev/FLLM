# SPDX-License-Identifier: GPL-2.0-or-later
# Use the installed ELF, since the staging machine may have another CPU.
function(fllm_package_architecture executable output)
    file(READ "${executable}" header LIMIT 20 HEX)
    # ELFCLASS64, ELFDATA2LSB, then e_machine at byte 18.
    string(LENGTH "${header}" length)
    if(length EQUAL 40 AND header MATCHES "^7f454c460201")
        string(SUBSTRING "${header}" 36 4 machine)
        if(machine STREQUAL "3e00")
            set(${output} x86_64 PARENT_SCOPE)
            return()
        elseif(machine STREQUAL "f300")
            set(${output} riscv64 PARENT_SCOPE)
            return()
        endif()
    endif()
    set(${output} "" PARENT_SCOPE)
endfunction()
