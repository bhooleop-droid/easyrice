cmake_minimum_required(VERSION 3.20)
project(easyricehelper LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

# Find Qt6 components
find_package(Qt6 REQUIRED COMPONENTS Core Qml)

# Define QML module
qt_add_library(easyricehelper SHARED)

qt_add_qml_module(easyricehelper
    URI EasyRiceHelper
    VERSION 1.0
    SOURCES
        plugin.h
        plugin.cpp
)

target_link_libraries(easyricehelper PRIVATE Qt6::Core Qt6::Qml)

# Install directives
install(TARGETS easyricehelper
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
