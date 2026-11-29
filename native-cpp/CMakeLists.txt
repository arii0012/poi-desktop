cmake_minimum_required(VERSION 3.24)
project(poidester VERSION 2.0.0 LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
find_package(Qt6 6.6 REQUIRED COMPONENTS Quick QuickControls2 Quick3D QuickTimeline Widgets Multimedia Network)
qt_standard_project_setup(REQUIRES 6.6)
qt_add_executable(poidester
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
  src/ProductivityManager.h
  src/ProductivityManager.cpp
  src/NotificationManager.h
  src/NotificationManager.cpp
  src/UpdateChecker.h
  src/UpdateChecker.cpp
)
qt_add_qml_module(poidester
  URI Poidester
  VERSION 1.0
  QML_FILES qml/Main.qml qml/WallpaperView.qml qml/HelpTip.qml qml/WidgetsDashboard.qml qml/ProductivityPanel.qml qml/AmbientEffects.qml qml/WallpaperGallery.qml qml/EffectsPanel.qml qml/DesktopPreview.qml qml/ElectricLogo.qml qml/HoverGradientText.qml qml/AnimatedActionButton.qml qml/CometDial.qml qml/WidgetLayoutEditor.qml qml/AppearanceStudio.qml qml/ModelStudio.qml qml/ColorPicker.qml qml/NotificationCenter.qml qml/NotificationToast.qml qml/DiagnosticsPanel.qml qml/ProceduralShowcase.qml qml/DownloadActionButton.qml qml/GlideSelect.qml qml/PoidesterButton.qml qml/PoidesterTextField.qml qml/PoidesterSlider.qml qml/PoidesterScrollBar.qml qml/PoidesterCheckBox.qml qml/PoidesterSwitch.qml qml/PoidesterComboBox.qml qml/PoidesterToolButton.qml qml/PoidesterProgressBar.qml qml/PoidesterButton.qml qml/PoidesterTextField.qml qml/PoidesterSlider.qml qml/PoidesterScrollBar.qml qml/PoidesterCheckBox.qml qml/PoidesterSwitch.qml qml/PoidesterComboBox.qml
)
target_link_libraries(poidester PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::Quick3D Qt6::QuickTimeline Qt6::Widgets Qt6::Multimedia Qt6::Network)
if(WIN32)
  target_link_libraries(poidester PRIVATE ole32 uuid)
endif()
if(WIN32)
  set_target_properties(poidester PROPERTIES WIN32_EXECUTABLE TRUE)
endif()
# Bundle Qt's shader baker so the in-app GLSL editor works outside the build machine.
get_target_property(_qt_core_dll Qt6::Core IMPORTED_LOCATION_RELEASE)
if(NOT _qt_core_dll)
  get_target_property(_qt_core_dll Qt6::Core IMPORTED_LOCATION)
endif()
if(_qt_core_dll)
  get_filename_component(_qt_bin_dir "${_qt_core_dll}" DIRECTORY)
  find_program(QSB_EXECUTABLE NAMES qsb qsb.exe HINTS "${_qt_bin_dir}" REQUIRED)
  find_file(QTSHADERTOOLS_DLL NAMES Qt6ShaderTools.dll HINTS "${_qt_bin_dir}" REQUIRED)
  add_custom_command(TARGET poidester POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E copy_if_different "${QSB_EXECUTABLE}" "$<TARGET_FILE_DIR:poidester>/qsb.exe"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different "${QTSHADERTOOLS_DLL}" "$<TARGET_FILE_DIR:poidester>/Qt6ShaderTools.dll"
    VERBATIM
  )
endif()
install(TARGETS poidester RUNTIME DESTINATION bin)

qt_add_resources(poidester poidester_branding PREFIX "/" FILES assets/poidester-avatar.svg assets/models/poidester-sofa.gltf assets/models/poidester-armchair.gltf assets/models/poidester-coffee-table.gltf assets/models/poidester-desk-lamp.gltf assets/models/poidester-plant.gltf assets/models/poidester-bookshelf.gltf assets/models/poidester-floor-speaker.gltf assets/models/poidester-bar-stool.gltf assets/models/poidester-vase.gltf)
