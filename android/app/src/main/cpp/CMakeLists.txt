cmake_minimum_required(VERSION 3.22.1)
project(perfmtk_shm_jni C)

add_library(perfmtk_shm_jni SHARED shm_seqlock_jni.c)

target_compile_options(perfmtk_shm_jni PRIVATE
    -std=c17
    -Wall
    -Wextra
    -Werror
    -O2
    -fstack-protector-strong
)

target_link_options(perfmtk_shm_jni PRIVATE
    -Wl,-z,max-page-size=16384
)
