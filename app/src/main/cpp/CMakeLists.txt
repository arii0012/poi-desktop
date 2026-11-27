cmake_minimum_required(VERSION 3.22.1)
project(codewall_engine)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -O3 -ffast-math -fno-exceptions -fno-rtti")

set(ENGINE_SOURCES
    engine/Engine.cpp
    engine/Renderer.cpp
    engine/CameraControllers.cpp
    engine/PostProcessPipeline.cpp
    engine/ParticleSystem.cpp
    engine/ModelLoader.cpp
    engine/UBO.cpp
    jni/engine_jni.cpp
)

add_library(codewall_engine SHARED ${ENGINE_SOURCES})

target_include_directories(codewall_engine PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}
    ${CMAKE_CURRENT_SOURCE_DIR}/engine
    ${CMAKE_CURRENT_SOURCE_DIR}/third_party
)

find_library(log-lib log)
find_library(android-lib android)
find_library(EGL-lib EGL)
find_library(GLESv3-lib GLESv3)

target_link_libraries(codewall_engine
    ${log-lib}
    ${android-lib}
    ${EGL-lib}
    ${GLESv3-lib}
)
