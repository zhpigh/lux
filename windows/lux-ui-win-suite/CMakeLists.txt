# SPDX-License-Identifier: MIT OR Apache-2.0
cmake_minimum_required(VERSION 3.20)
project(lux_ui_win_suite VERSION 2.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

option(LUX_WIN_SUITE_BUILD_SHARED "Build shared library for Rust FFI" OFF)
option(LUX_WIN_SUITE_BUILD_TESTS "Build C++20 unit tests" ON)

set(LUX_WIN_CORE_WIDGET_SOURCES
    ../lux-ui-win/src/components.cpp
    ../lux-ui-win/src/components_primitives.cpp
    ../lux-ui-win/src/components_overlay.cpp
    ../lux-ui-win/src/widgets.cpp
    ../lux-ui-win/src/widgets_extra.cpp
)

set(LUX_WIN_SUITE_SOURCES
    src/lux_cmd_list_store.cpp
    src/lux_render_bridge.cpp
    src/settings_pages.cpp
    src/settings_d2d_builder.cpp
    src/settings_ai_mcp_render.cpp
    src/settings_pages_render.cpp
    src/slots/non_activating_overlay.cpp
    src/slots/dxgi_video_slot.cpp
    src/slots/native_content_host.cpp
    src/slots/tray_popover_host.cpp
    src/slots/unified_composer_and_canvas.cpp
    ${LUX_WIN_CORE_WIDGET_SOURCES}
)

if(LUX_WIN_SUITE_BUILD_SHARED)
    add_library(lux_win_suite SHARED ${LUX_WIN_SUITE_SOURCES})
    target_compile_definitions(lux_win_suite PRIVATE LUX_WIN_SUITE_EXPORTS)
else()
    add_library(lux_win_suite STATIC ${LUX_WIN_SUITE_SOURCES})
endif()

target_include_directories(lux_win_suite
    PUBLIC
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
        $<INSTALL_INTERFACE:include>
    PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}/src
        ${CMAKE_CURRENT_SOURCE_DIR}/../lux-ui-win/include
)

if(MSVC)
    target_compile_options(lux_win_suite PRIVATE /W4 /WX /utf-8 /permissive-)
else()
    target_compile_options(lux_win_suite PRIVATE -Wall -Wextra -Wpedantic -Werror)
endif()

if(WIN32)
    target_compile_definitions(lux_win_suite PRIVATE
        UNICODE
        _UNICODE
        WIN32_LEAN_AND_MEAN
        NOMINMAX
    )
    target_link_libraries(lux_win_suite PUBLIC
        d2d1
        dwrite
        d3d11
        dxgi
        dwmapi
        user32
        gdi32
        shell32
        ole32
        uxtheme
    )
endif()

if(LUX_WIN_SUITE_BUILD_TESTS)
    enable_testing()
    add_executable(test_win_suite tests/test_win_suite.cpp)
    target_link_libraries(test_win_suite PRIVATE lux_win_suite)
    if(MSVC)
        target_compile_options(test_win_suite PRIVATE /W4 /WX /utf-8 /permissive-)
    else()
        target_compile_options(test_win_suite PRIVATE -Wall -Wextra -Wpedantic -Werror)
    endif()
    add_test(NAME lux_win_suite_unit_tests COMMAND test_win_suite)
endif()
