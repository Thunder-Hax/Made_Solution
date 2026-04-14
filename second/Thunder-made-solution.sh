#!/bin/bash

echo "======================================"
echo " Thunder Project Full Setup (FIXED)"
echo "======================================"

############################################
# IMPORTANT ROOT FIX
############################################
cd "$(dirname "$0")" || exit
ROOT_DIR=$(pwd)

mkdir -p Thunder
cd Thunder || exit

mkdir -p source dependencies build

############################################
# Clone Dependencies
############################################
echo "Cloning dependencies..."

git clone --recursive https://github.com/koteykaby/winmm-proxy.git dependencies/winmm-proxy
git clone --recursive https://github.com/ocornut/imgui.git dependencies/imgui
git clone --recursive https://github.com/TsudaKageyu/minhook.git dependencies/minhook
git clone --recursive https://github.com/lsalzman/enet.git dependencies/enet
git clone --recursive https://github.com/machinezone/IXWebSocket.git dependencies/ixwebsocket
git clone --recursive https://github.com/madler/zlib.git dependencies/zlib
git clone --recursive https://github.com/nlohmann/json.git dependencies/json
git clone --recursive https://github.com/curl/curl.git dependencies/curl

git clone --recursive https://github.com/nothings/stb.git dependencies/stb
git clone --recursive https://github.com/tsl0922/ImPlay.git dependencies/ImPlay

git clone https://github.com/brofield/simpleini.git dependencies/simpleini
cd dependencies/simpleini && git checkout fe082fa81f4a55ddceb55056622136be616b3c6f && cd ../../

git clone https://github.com/zeux/pugixml.git dependencies/pugixml
cd dependencies/pugixml && git checkout d902709da2cdb2ce943a369047ee0dfc0fc29288 && cd ../../

git clone https://github.com/tronkko/dirent.git dependencies/dirent
cd dependencies/dirent && git checkout 4751dc05edd3e1d5429c8540cd95e7bf52d12a36 && cd ../../

git clone --recursive https://github.com/discord/discord-rpc.git dependencies/discord-rpc
git clone --recursive https://github.com/JochenKalmbach/StackWalker.git dependencies/StackWalker
git clone --recursive https://github.com/miloyip/rapidjson.git dependencies/rapidjson

git clone --recursive https://github.com/opencv/opencv.git dependencies/opencv
git clone --recursive https://github.com/opencv/opencv_contrib.git dependencies/opencv_contrib

############################################
# Java
############################################
echo "Checking Java..."
if ! command -v java &> /dev/null; then
    winget install -e --id OpenJDK.OpenJDK.17
fi

JAVA_CMD=$(where java | head -n 1)
JAVA_HOME=$(dirname "$(dirname "$JAVA_CMD")")

############################################
# ZLIB BUILD
############################################
echo "Building ZLIB..."

mkdir -p dependencies/zlib/build
cd dependencies/zlib/build

cmake -G "Visual Studio 17 2022" -A x64 .. \
    -DCMAKE_INSTALL_PREFIX=../install \
    -DBUILD_SHARED_LIBS=OFF

cmake --build . --config Release --target INSTALL
cd ../../../

ZLIB_ROOT="$ROOT_DIR/Thunder/dependencies/zlib/install"
ZLIB_INCLUDE_DIR="$ZLIB_ROOT/include"
ZLIB_LIBRARY_RELEASE="$ZLIB_ROOT/lib/z.lib"

############################################
# IXWebSocket
############################################
echo "Building IXWebSocket..."

mkdir -p dependencies/ixwebsocket/build
cd dependencies/ixwebsocket/build

cmake -G "Visual Studio 17 2022" -A x64 .. \
    -DCMAKE_INSTALL_PREFIX=../install \
    -DIXWEBSOCKET_USE_OPENSSL=OFF \
    -DZLIB_ROOT="$ZLIB_ROOT" \
    -DZLIB_INCLUDE_DIR="$ZLIB_INCLUDE_DIR" \
    -DZLIB_LIBRARY="$ZLIB_LIBRARY_RELEASE"

cmake --build . --config Release --target INSTALL
cd ../../../

############################################
# OpenCV BUILD (IMPORTANT FIX)
############################################
echo "Building OpenCV..."

mkdir -p dependencies/opencv/build
cd dependencies/opencv/build

cmake -G "Visual Studio 17 2022" -A x64 .. \
    -DCMAKE_INSTALL_PREFIX=../install \
    -DOPENCV_EXTRA_MODULES_PATH=../../opencv_contrib/modules \
    -DBUILD_opencv_world=ON \
    -DBUILD_SHARED_LIBS=OFF \
    -DBUILD_WITH_STATIC_CRT=OFF \
    -DBUILD_TESTS=OFF \
    -DBUILD_PERF_TESTS=OFF \
    -DBUILD_EXAMPLES=OFF \
    -DBUILD_opencv_python=OFF \
    -DBUILD_opencv_python3=OFF \
    -DWITH_JAVA=ON \
    -DJAVA_INCLUDE_PATH="$JAVA_HOME/include" \
    -DJAVA_INCLUDE_PATH2="$JAVA_HOME/include/win32" \
    -DOPENCV_ENABLE_NONFREE=ON \
    -DCMAKE_DEBUG_POSTFIX=d

cmake --build . --config Release --target INSTALL
cd ../../../

############################################
# CMakeLists.txt (FIXED OPEN_CV)
############################################
echo "Generating CMakeLists.txt..."

cat <<EOF > CMakeLists.txt
cmake_minimum_required(VERSION 3.20)
project(Thunder LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)

############################################
# ZLIB
############################################
set(ZLIB_ROOT "\${CMAKE_SOURCE_DIR}/dependencies/zlib/install")
set(ZLIB_INCLUDE_DIR "\${ZLIB_ROOT}/include")
set(ZLIB_LIBRARY "\${ZLIB_ROOT}/lib/z.lib")

include_directories(\${ZLIB_INCLUDE_DIR})

############################################
# Sources
############################################
file(GLOB_RECURSE THUNDER_SOURCES source/*.cpp)
file(GLOB WINMM_PROXY dependencies/winmm-proxy/*.c dependencies/winmm-proxy/*.cpp)

############################################
# MinHook
############################################
add_library(MinHook STATIC
    dependencies/minhook/src/buffer.c
    dependencies/minhook/src/hook.c
    dependencies/minhook/src/trampoline.c
    dependencies/minhook/src/hde/hde32.c
    dependencies/minhook/src/hde/hde64.c
)
target_include_directories(MinHook PUBLIC dependencies/minhook/include)

############################################
# ImGui
############################################
set(IMGUI_DIR \${CMAKE_SOURCE_DIR}/dependencies/imgui)
add_library(ImGui STATIC
    \${IMGUI_DIR}/imgui.cpp
    \${IMGUI_DIR}/imgui_draw.cpp
    \${IMGUI_DIR}/imgui_tables.cpp
    \${IMGUI_DIR}/imgui_widgets.cpp
    \${IMGUI_DIR}/backends/imgui_impl_win32.cpp
    \${IMGUI_DIR}/backends/imgui_impl_dx12.cpp
)
target_include_directories(ImGui PUBLIC \${IMGUI_DIR} \${IMGUI_DIR}/backends)

############################################
# ENet
############################################
add_subdirectory(dependencies/enet)

############################################
# IXWebSocket
############################################
add_subdirectory(dependencies/ixwebsocket)

############################################
# JSON
############################################
add_subdirectory(dependencies/json)

############################################
# OPEN_CV FIX (IMPORTANT)
############################################
set(OpenCV_DIR "\${CMAKE_SOURCE_DIR}/dependencies/opencv/install")
set(CMAKE_PREFIX_PATH "\${CMAKE_SOURCE_DIR}/dependencies/opencv/install")

find_package(OpenCV REQUIRED)

############################################
# THUNDER DLL
############################################
add_library(Thunder SHARED
    \${THUNDER_SOURCES}
    \${WINMM_PROXY}
)

target_link_libraries(Thunder PRIVATE
    MinHook
    ImGui
    enet
    ixwebsocket
    nlohmann_json::nlohmann_json
    \${OpenCV_LIBS}
    \${ZLIB_LIBRARY}
    d3d12.lib dxgi.lib dxguid.lib
    Ws2_32.lib Crypt32.lib Normaliz.lib Wldap32.lib
)

set_target_properties(Thunder PROPERTIES OUTPUT_NAME winmm)
EOF

############################################
# GENERATE BUILD
############################################
echo "Generating Visual Studio Solution..."

cmake -G "Visual Studio 17 2022" -A x64 -S . -B build

echo ""
echo "======================================"
echo " SETUP COMPLETE (FIXED VERSION)"
echo "======================================"
read -p "Press Enter to finish..."