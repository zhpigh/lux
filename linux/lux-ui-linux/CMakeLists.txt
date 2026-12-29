# SPDX-License-Identifier: MIT OR Apache-2.0
# Copyright (c) 2026 Lux UI Contributors
# Clean-room native Linux GTK4 UI framework (lux-ui v2.0 Linux)

cmake_minimum_required(VERSION 3.20)
project(lux_ui_linux VERSION 2.0.0 LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

option(LUX_ENABLE_GTK4 "Link against system GTK4 when available" ON)
option(LUX_ENABLE_WEBKITGTK "Enable WebKitGTK 6.0 slot support for sen" ON)
option(LUX_BUILD_EXAMPLES "Build lux_showcase_linux example" ON)
option(LUX_BUILD_TESTS "Build pure C11 unit test suite" ON)

set(LUX_LINUX_SOURCES
  src/lux_gtk_svg.c
  src/lux_gtk_svg_cairo.c
  src/lux_gtk_theme.c
  src/lux_gtk_shell.c
  src/lux_gtk_host.c
  src/lux_gtk_components.c
  src/lux_gtk_controls.c
  src/lux_gtk_overlays.c
  src/lux_gtk_widgets_extra.c
  src/lux_gtk_widgets_data.c
  src/lux_gtk_settings.c
  src/lux_gtk_settings_pages.c
  src/lux_gtk_slots.c
)

add_library(lux_ui_linux STATIC ${LUX_LINUX_SOURCES})
add_library(LuxUI::Linux ALIAS lux_ui_linux)

target_include_directories(lux_ui_linux
  PUBLIC
    $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
    $<INSTALL_INTERFACE:include>
)
target_include_directories(lux_ui_linux SYSTEM
  PUBLIC
    $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/../../tokens/generated/linux>
)

target_link_libraries(lux_ui_linux PUBLIC m)

target_compile_options(lux_ui_linux PRIVATE
  -Wall -Wextra -Werror -Wpedantic -Wshadow -Wno-overlength-strings
)

if(LUX_ENABLE_GTK4)
  find_package(PkgConfig QUIET)
  if(PkgConfig_FOUND)
    pkg_check_modules(GTK4 QUIET IMPORTED_TARGET gtk4>=4.12)
    if(GTK4_FOUND)
      target_compile_definitions(lux_ui_linux PUBLIC LUX_HAS_GTK4=1)
      target_link_libraries(lux_ui_linux PUBLIC PkgConfig::GTK4)
      if(LUX_ENABLE_WEBKITGTK)
        pkg_check_modules(WEBKITGTK QUIET IMPORTED_TARGET webkitgtk-6.0)
        if(WEBKITGTK_FOUND)
          target_compile_definitions(lux_ui_linux PUBLIC LUX_HAS_WEBKITGTK=1)
          target_link_libraries(lux_ui_linux PUBLIC PkgConfig::WEBKITGTK)
        endif()
      endif()
    endif()
  endif()
endif()

if(LUX_BUILD_EXAMPLES)
  add_executable(lux_showcase_linux examples/lux_showcase_linux.c)
  target_link_libraries(lux_showcase_linux PRIVATE lux_ui_linux)
  target_compile_options(lux_showcase_linux PRIVATE -Wall -Wextra -Werror -Wpedantic -Wno-overlength-strings)
endif()

if(LUX_BUILD_TESTS)
  enable_testing()
  add_executable(test_lux_linux_core tests/test_lux_linux_core.c)
  target_link_libraries(test_lux_linux_core PRIVATE lux_ui_linux)
  target_compile_options(test_lux_linux_core PRIVATE -Wall -Wextra -Werror -Wpedantic -Wno-overlength-strings)
  add_test(NAME lux_linux_core COMMAND test_lux_linux_core)
endif()
