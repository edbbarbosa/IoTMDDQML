cmake_minimum_required(VERSION 3.16)

project(IoTMDDQML VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2)

qt_standard_project_setup(REQUIRES 6.8)

set(CPP_FILES
    main.cpp
    treenode.h
    treenode.cpp
    projecttreemodel.h
    projecttreemodel.cpp
)
list(TRANSFORM CPP_FILES PREPEND "src/")

set(QML_FILENAMES
    Main.qml
    NewThingDialog.qml
    EditServerDialog.qml
    EditProtocolDialog.qml
    NewComponentDialog.qml
    NewControllerDialog.qml
    NewPortDialog.qml
    NewTopicDialog.qml
)
list(TRANSFORM QML_FILENAMES PREPEND "src/")

qt_add_executable(appIoTMDDQML
    ${CPP_FILES}
)

qt_add_qml_module(appIoTMDDQML
    URI IoTMDDQML
    SOURCES
        ${CPP_FILES}
    QML_FILES
        ${QML_FILENAMES}
)

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(appIoTMDDQML PROPERTIES
#    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.appIoTMDDQML
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appIoTMDDQML
    PRIVATE Qt6::Quick Qt6::QuickControls2
)

include(GNUInstallDirs)
install(TARGETS appIoTMDDQML
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
