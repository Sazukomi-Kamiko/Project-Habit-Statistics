cmake_minimum_required(VERSION 3.16)

project(HABITKIT VERSION 1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS
    Quick
    QuickControls2
    Sql
)
find_package(Qt6 QUIET COMPONENTS Charts)

qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(appHABBITKIT
    main.cpp
    include/managers/AppController.h
    src/managers/AppController.cpp
    include/managers/StudentController.h
    src/managers/StudentController.cpp
    include/database/DatabaseManager.h
    src/database/DatabaseManager.cpp
    include/models/HabitModel.h
    src/models/HabitModel.cpp
)

target_include_directories(appHABBITKIT PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/include
)

set_source_files_properties(qml/styles/Theme.qml PROPERTIES
    QT_QML_SINGLETON_TYPE TRUE
)

qt_add_qml_module(appHABBITKIT
    URI HABITKIT
    VERSION 1.0
    QML_FILES
        qml/Main.qml
        qml/styles/Theme.qml
        qml/components/BottomNavBar.qml
        qml/pages/TodayPage.qml
        qml/pages/HabitsPage.qml
        qml/pages/OverviewPage.qml
        qml/pages/AnalyticsPage.qml
        qml/pages/SettingsPage.qml
)

set_target_properties(appHABBITKIT PROPERTIES
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
    QT_ANDROID_PACKAGE_NAME "com.habitkit.student"
    QT_ANDROID_VERSION_NAME "1.0.0"
    QT_ANDROID_VERSION_CODE 1
)

if(ANDROID AND EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/android/AndroidManifest.xml")
    set_property(TARGET appHABBITKIT PROPERTY
        QT_ANDROID_PACKAGE_SOURCE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/android"
    )
endif()

target_link_libraries(appHABBITKIT PRIVATE
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::Sql
)

if(Qt6Charts_FOUND)
    target_link_libraries(appHABBITKIT PRIVATE Qt6::Charts)
endif()

include(GNUInstallDirs)
install(TARGETS appHABBITKIT
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)