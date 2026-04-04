cmake_minimum_required(VERSION 3.16)
project(Jeu VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick Core)

qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(appJeu
    main.cpp
    # ── Étape 1 : Tile ──────────────────────────
    Tile.h
    Tile.cpp
    # ── Étape 1 : Board ─────────────────────────
    Board.h
    Board.cpp
    # ── Étape 2 : GameEngine ────────────────────
    GameEngine.h
    GameEngine.cpp
    # ── Étape 4 : Extensions ────────────────────
    HistoryManager.h
    HistoryManager.cpp
    SaveManager.h
    SaveManager.cpp
)

qt_add_qml_module(appJeu
    URI Jeu
    QML_FILES
        Main.qml
)

set_target_properties(appJeu PROPERTIES
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appJeu
    PRIVATE Qt6::Quick Qt6::Core
)

include(GNUInstallDirs)
install(TARGETS appJeu
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
