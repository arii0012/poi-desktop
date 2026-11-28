cmake_minimum_required(VERSION 3.24)
project(CodeWall3D VERSION 2.0.0 LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
find_package(Qt6 6.6 REQUIRED COMPONENTS Quick QuickControls2 Quick3D Widgets Multimedia GuiPrivate ShaderToolsPrivate)
qt_standard_project_setup(REQUIRES 6.6)
qt_add_executable(CodeWall3D
  src/main.cpp
  src/WindowController.h
  src/WindowController.cpp
  src/AppSettings.h
  src/AppSettings.cpp
  src/DisplayManager.h
  src/DisplayManager.cpp
  src/SystemIntegration.h
  src/SystemIntegration.cpp
  src/SystemMonitor.h
  src/SystemMonitor.cpp
  src/NowPlaying.h
  src/NowPlaying.cpp
  src/VideoCapture.h
  src/VideoCapture.cpp
  src/ShaderCompiler.h
  src/ShaderCompiler.cpp
  src/WallpaperManager.h
  src/WallpaperManager.cpp
  src/AudioReactive.h
  src/AudioReactive.cpp
  src/AudioLoopbackWorker.h
  src/AudioLoopbackWorker.cpp
  src/FeatureFlags.h
  src/FeatureFlags.cpp
)
qt_add_qml_module(CodeWall3D
  URI CodeWall
  VERSION 1.0
  QML_FILES qml/Main.qml qml/WallpaperView.qml qml/HelpTip.qml
)
target_link_libraries(CodeWall3D PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::Quick3D Qt6::Widgets Qt6::Multimedia Qt6::GuiPrivate Qt6::ShaderToolsPrivate)
if(WIN32)
  target_link_libraries(CodeWall3D PRIVATE ole32 uuid)
endif()
if(WIN32)
  set_target_properties(CodeWall3D PROPERTIES WIN32_EXECUTABLE TRUE)
endif()
install(TARGETS CodeWall3D RUNTIME DESTINATION bin)
