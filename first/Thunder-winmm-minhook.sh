#!/bin/bash

echo "=== Thunder Project Setup ==="

mkdir -p Thunder
cd Thunder || exit

mkdir -p source
mkdir -p dependencies
mkdir -p build

echo "Cloning dependencies..."

git clone --recursive https://github.com/koteykaby/winmm-proxy.git dependencies/winmm-proxy
git clone --recursive https://github.com/ocornut/imgui.git dependencies/imgui
git clone --recursive https://github.com/TsudaKageyu/minhook.git dependencies/minhook

echo "Generating CMakeLists.txt..."

cat <<EOF > CMakeLists.txt
cmake_minimum_required(VERSION 3.20)
project(Thunder LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

if(NOT WIN32)
    message(FATAL_ERROR "Windows only")
endif()

if(NOT CMAKE_SIZEOF_VOID_P EQUAL 8)
    message(FATAL_ERROR "x64 only")
endif()

# ===============================
# Output
# ===============================
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY \${CMAKE_SOURCE_DIR}/Build/\$<CONFIG>)
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY \${CMAKE_SOURCE_DIR}/Build/\$<CONFIG>)
set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY \${CMAKE_SOURCE_DIR}/Build/Lib)

# ===============================
# Thunder sources
# ===============================
file(GLOB_RECURSE THUNDER_SOURCES
    source/*.cpp
)

# ===============================
# WinMM proxy
# ===============================
file(GLOB WINMM_PROXY
    dependencies/winmm-proxy/*.c
    dependencies/winmm-proxy/*.cpp
)

# ===============================
# MinHook
# ===============================
add_library(MinHook STATIC
    dependencies/minhook/src/buffer.c
    dependencies/minhook/src/hook.c
    dependencies/minhook/src/trampoline.c
    dependencies/minhook/src/hde/hde32.c
    dependencies/minhook/src/hde/hde64.c
)

target_include_directories(MinHook PUBLIC
    dependencies/minhook/include
)

target_compile_definitions(MinHook PRIVATE
    MH_STATIC
)

# ===============================
# ImGui
# ===============================
set(IMGUI_DIR \${CMAKE_SOURCE_DIR}/dependencies/imgui)

add_library(ImGui STATIC
    \${IMGUI_DIR}/imgui.cpp
    \${IMGUI_DIR}/imgui_draw.cpp
    \${IMGUI_DIR}/imgui_tables.cpp
    \${IMGUI_DIR}/imgui_widgets.cpp
    \${IMGUI_DIR}/backends/imgui_impl_win32.cpp
    \${IMGUI_DIR}/backends/imgui_impl_dx12.cpp
)

target_include_directories(ImGui PUBLIC
    \${IMGUI_DIR}
    \${IMGUI_DIR}/backends
)

# ===============================
# Thunder DLL
# ===============================
add_library(Thunder SHARED
    \${THUNDER_SOURCES}
    \${WINMM_PROXY}
)

target_include_directories(Thunder PRIVATE
    source
    dependencies/minhook/include
    dependencies/imgui
    dependencies/imgui/backends
)

target_link_libraries(Thunder PRIVATE
    MinHook
    ImGui
    d3d12.lib
    dxgi.lib
    dxguid.lib
    Ws2_32.lib
    Crypt32.lib
    Normaliz.lib
    Wldap32.lib
)

# ===============================
# Compile options
# ===============================
target_compile_options(Thunder PRIVATE
    /W3
    \$<\$<CONFIG:Debug>:/Od /Zi>
    \$<\$<CONFIG:Release>:/O2>
)

# ===============================
# Proxy output
# ===============================
set_target_properties(Thunder PROPERTIES
    OUTPUT_NAME winmm
)
EOF

echo "CMakeLists.txt created."

echo "Generating Visual Studio solution..."

cmake -G "Visual Studio 17 2022" -A x64 -S . -B build

echo ""
echo "======================================"
echo "Setup finished"
echo "Open: Thunder/build/Thunder.sln"
echo "======================================"

read -p "Press Enter to continue..."