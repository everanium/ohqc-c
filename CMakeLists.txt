# Copyright (c) 2026 Andrey Kuvshinov
# Dual-licensed under Apache-2.0 OR MIT.

cmake_minimum_required(VERSION 3.16)
project(ohqc VERSION 0.2.0 LANGUAGES C ASM)

set(CMAKE_C_STANDARD 99)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

set(OHQC_C_SRCS
    constants.c
    cpu.c
    cpu_amd64.c
    cpu_arm64.c
    cpu_other.c
    ohqc_purec.c
    ohqc_amd64.c
    ohqc_arm64.c
    ohqc_other.c
)

if(MSVC)
    if(CMAKE_SYSTEM_PROCESSOR MATCHES "AMD64|x86_64")
        enable_language(ASM_MASM)
        set(OHQC_ASM_SRCS msvc/ohqc_amd64.asm)
    elseif(CMAKE_SYSTEM_PROCESSOR MATCHES "ARM64|aarch64")
        enable_language(ASM_MARMASM)
        set(OHQC_ASM_SRCS msvc/ohqc_arm64.asm)
    else()
        set(OHQC_ASM_SRCS "")
    endif()
else()
    set(OHQC_ASM_SRCS
        ohqc_amd64.S
        ohqc_arm64.S
    )
    set_source_files_properties(${OHQC_ASM_SRCS} PROPERTIES LANGUAGE C)
endif()

add_library(ohqc_static STATIC ${OHQC_C_SRCS} ${OHQC_ASM_SRCS})
set_target_properties(ohqc_static PROPERTIES
    OUTPUT_NAME ohqc
    POSITION_INDEPENDENT_CODE ON
    C_VISIBILITY_PRESET hidden
    VISIBILITY_INLINES_HIDDEN ON
)
target_include_directories(ohqc_static PUBLIC ${CMAKE_CURRENT_SOURCE_DIR})

add_library(ohqc_shared SHARED ${OHQC_C_SRCS} ${OHQC_ASM_SRCS})
set_target_properties(ohqc_shared PROPERTIES
    OUTPUT_NAME ohqc
    VERSION ${PROJECT_VERSION}
    SOVERSION ${PROJECT_VERSION_MAJOR}
    C_VISIBILITY_PRESET hidden
    VISIBILITY_INLINES_HIDDEN ON
)
target_compile_definitions(ohqc_shared PRIVATE OHQC_SHARED_EXPORTS)
target_include_directories(ohqc_shared PUBLIC ${CMAKE_CURRENT_SOURCE_DIR})

if(WIN32)
    target_link_libraries(ohqc_static PUBLIC bcrypt)
    target_link_libraries(ohqc_shared PRIVATE bcrypt)
endif()

if(UNIX AND NOT APPLE)
    target_link_options(ohqc_shared PRIVATE "-Wl,-z,relro,-z,now,-z,noexecstack")
endif()

if(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang")
    include(CheckCCompilerFlag)
    set(OHQC_WARN_FLAGS
        -Wpedantic -Wall -Wextra -Wconversion -Wsign-conversion -Wshadow -Wvla
        -Wstrict-prototypes -Wmissing-prototypes -Wold-style-definition
        -Wcast-qual -Wcast-align -Wundef -Wformat=2
        -fstrict-aliasing -Wstrict-aliasing=2 -fvisibility=hidden -Werror
    )
    set(OHQC_CFI_FLAGS "")
    if(CMAKE_SYSTEM_PROCESSOR MATCHES "AMD64|x86_64")
        check_c_compiler_flag("-fcf-protection=full" OHQC_HAS_CF_PROTECTION)
        if(OHQC_HAS_CF_PROTECTION)
            list(APPEND OHQC_WARN_FLAGS "-fcf-protection=full")
            list(APPEND OHQC_CFI_FLAGS "-fcf-protection=full")
        endif()
    elseif(CMAKE_SYSTEM_PROCESSOR MATCHES "ARM64|aarch64")
        check_c_compiler_flag("-mbranch-protection=standard" OHQC_HAS_BRANCH_PROTECTION)
        if(OHQC_HAS_BRANCH_PROTECTION)
            list(APPEND OHQC_WARN_FLAGS "-mbranch-protection=standard")
            list(APPEND OHQC_CFI_FLAGS "-mbranch-protection=standard")
        endif()
    endif()
    target_compile_options(ohqc_static PRIVATE ${OHQC_WARN_FLAGS})
    target_compile_options(ohqc_shared PRIVATE ${OHQC_WARN_FLAGS})
    target_link_options(ohqc_shared PRIVATE -fvisibility=hidden ${OHQC_CFI_FLAGS})
endif()

enable_testing()
find_package(Threads REQUIRED)

add_executable(ohqc_test ohqc_test.c)
target_link_libraries(ohqc_test PRIVATE ohqc_static Threads::Threads)
if(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang")
    target_compile_options(ohqc_test PRIVATE ${OHQC_WARN_FLAGS})
endif()
add_test(NAME ohqc_test COMMAND ohqc_test)

add_executable(ohqc_zeroize_test ohqc_zeroize_test.c)
target_link_libraries(ohqc_zeroize_test PRIVATE ohqc_static)
if(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang")
    target_compile_options(ohqc_zeroize_test PRIVATE ${OHQC_WARN_FLAGS})
endif()
if(UNIX AND NOT APPLE)
    target_link_options(ohqc_test PRIVATE "-Wl,-z,relro,-z,now,-z,noexecstack")
    target_link_options(ohqc_zeroize_test PRIVATE "-Wl,-z,relro,-z,now,-z,noexecstack")
endif()
add_test(NAME ohqc_zeroize_test COMMAND ohqc_zeroize_test)
