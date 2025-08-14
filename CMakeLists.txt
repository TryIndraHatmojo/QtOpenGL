cmake_minimum_required(VERSION 3.16)

project(QtOpenGLPart4 VERSION 0.1 LANGUAGES CXX)

set(CMAKE_AUTOMOC ON)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick OpenGL QuickControls2)
find_package(OpenGL REQUIRED)


qt_add_executable(appQtOpenGLPart4
    main.cpp
    openglrenderer.h
    openglrenderer.cpp
)

qt_add_qml_module(appQtOpenGLPart4
    URI QtOpenGLPart4
    VERSION 1.0
    QML_FILES
        Main.qml
)

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(appQtOpenGLPart4 PROPERTIES
#    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.appQtOpenGLPart4
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appQtOpenGLPart4
    PRIVATE Qt6::Quick Qt6::OpenGL Qt6::QuickControls2 OpenGL::GL
)

include(GNUInstallDirs)
install(TARGETS appQtOpenGLPart4
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
