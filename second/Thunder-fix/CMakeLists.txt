cmake_minimum_required(VERSION 3.20)
project(Thunder LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)

############################################
# ZLIB
############################################
set(ZLIB_ROOT "${CMAKE_SOURCE_DIR}/dependencies/zlib/install")
set(ZLIB_INCLUDE_DIR "${ZLIB_ROOT}/include")
set(ZLIB_LIBRARY "${ZLIB_ROOT}/lib/z.lib")

include_directories(${ZLIB_INCLUDE_DIR})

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
set(IMGUI_DIR ${CMAKE_SOURCE_DIR}/dependencies/imgui)
add_library(ImGui STATIC
    ${IMGUI_DIR}/imgui.cpp
    ${IMGUI_DIR}/imgui_draw.cpp
    ${IMGUI_DIR}/imgui_tables.cpp
    ${IMGUI_DIR}/imgui_widgets.cpp
    ${IMGUI_DIR}/backends/imgui_impl_win32.cpp
    ${IMGUI_DIR}/backends/imgui_impl_dx12.cpp
)
target_include_directories(ImGui PUBLIC ${IMGUI_DIR} ${IMGUI_DIR}/backends)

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
set(OpenCV_DIR "${CMAKE_SOURCE_DIR}/dependencies/opencv/install")
set(CMAKE_PREFIX_PATH "${CMAKE_SOURCE_DIR}/dependencies/opencv/install")

find_package(OpenCV REQUIRED)
 # Ensure the linker can find OpenCV module libraries when OpenCV provides plain
 # library names (e.g. opencv_calib3d.lib) instead of full paths. Also build a
 # list of full-path OpenCV libs from the packaged staticlib folder to avoid
 # missing-version-name issues when the importer emits unversioned names.
set(MY_OPENCV_LIBS "")
set(OPENCV_STATICLIB_DIR "${CMAKE_SOURCE_DIR}/dependencies/opencv/install/x64/vc17/staticlib")
if(EXISTS "${OPENCV_STATICLIB_DIR}")
    link_directories("${OPENCV_STATICLIB_DIR}")
    file(GLOB OPENCV_LIB_FILES "${OPENCV_STATICLIB_DIR}/*.lib")
    if(OPENCV_LIB_FILES)
        list(APPEND MY_OPENCV_LIBS ${OPENCV_LIB_FILES})
    endif()
endif()
if(MY_OPENCV_LIBS)
    # Prefer full-path OpenCV libs when available to avoid missing unversioned names
    set(OpenCV_LIBS ${MY_OPENCV_LIBS})
endif()

############################################
# THUNDER DLL
############################################
add_library(Thunder SHARED
    ${THUNDER_SOURCES}
    ${WINMM_PROXY}
)

target_link_libraries(Thunder PRIVATE
    MinHook
    ImGui
    enet
    ixwebsocket
    nlohmann_json::nlohmann_json
    ${OpenCV_LIBS}
    ${ZLIB_LIBRARY}
    d3d12.lib dxgi.lib dxguid.lib
    Ws2_32.lib Crypt32.lib Normaliz.lib Wldap32.lib
)

set_target_properties(Thunder PROPERTIES OUTPUT_NAME winmm)
