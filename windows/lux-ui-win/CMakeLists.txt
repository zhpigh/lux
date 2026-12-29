cmake_minimum_required(VERSION 3.20)
project(lux_ui_win VERSION 2.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

option(LUX_UI_WIN_BUILD_TESTS "Build unit tests for lux-ui-win core" ON)
option(LUX_UI_WIN_BUILD_SHOWCASE "Build lux_showcase_win preview executable" ON)

set(LUX_CORE_SOURCES
    src/svg_path.cpp
    src/layout.cpp
    src/components.cpp
    src/components_primitives.cpp
    src/components_overlay.cpp
    src/widgets.cpp
    src/widgets_extra.cpp
    src/motion.cpp
    src/orb_motion.cpp
    src/single_instance.cpp
    src/c_abi.cpp
)

set(LUX_WIN32_SOURCES
    src/win32/d2d_svg_icon.cpp
    src/win32/mica.cpp
    src/win32/d2d_warp.cpp
    src/win32/d2d_offscreen_png.cpp
    src/win32/single_instance.cpp
    src/win32/tray_icon.cpp
    src/win32/window.cpp
)

if(WIN32)
    add_library(lux_ui_win STATIC ${LUX_CORE_SOURCES} ${LUX_WIN32_SOURCES})
    target_compile_definitions(lux_ui_win PUBLIC UNICODE _UNICODE WIN32_LEAN_AND_MEAN NOMINMAX)
    target_link_libraries(lux_ui_win PUBLIC
        d2d1
        dwrite
        dwmapi
        d3d11
        dxgi
        imm32
        windowscodecs
        uuid
        shell32
        user32
        gdi32
        advapi32
        ole32
    )
else()
    add_library(lux_ui_win STATIC ${LUX_CORE_SOURCES})
endif()

target_include_directories(lux_ui_win
    PUBLIC
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
        $<INSTALL_INTERFACE:include>
    PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}/src
)

if(MSVC)
    target_compile_options(lux_ui_win PRIVATE /W4 /WX /permissive- /utf-8)
else()
    target_compile_options(lux_ui_win PRIVATE -Wall -Wextra -Wpedantic -Werror)
endif()

if(LUX_UI_WIN_BUILD_SHOWCASE)
    set(LUX_SUITE_SETTINGS_SOURCES
        ../lux-ui-win-suite/src/lux_cmd_list_store.cpp
        ../lux-ui-win-suite/src/settings_pages.cpp
        ../lux-ui-win-suite/src/settings_d2d_builder.cpp
        ../lux-ui-win-suite/src/settings_ai_mcp_render.cpp
        ../lux-ui-win-suite/src/settings_pages_render.cpp
        ../lux-ui-win-suite/src/lux_render_bridge.cpp
    )
    if(WIN32)
        add_executable(lux_showcase_win WIN32 examples/lux_showcase_win.cpp ${LUX_SUITE_SETTINGS_SOURCES})
    else()
        add_executable(lux_showcase_win examples/lux_showcase_win.cpp ${LUX_SUITE_SETTINGS_SOURCES})
    endif()
    target_link_libraries(lux_showcase_win PRIVATE lux_ui_win)
    target_include_directories(lux_showcase_win PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}/include
        src
        ../lux-ui-win-suite/include
        ../lux-ui-win-suite/src
    )
    if(WIN32)
        target_compile_definitions(lux_showcase_win PRIVATE UNICODE _UNICODE WIN32_LEAN_AND_MEAN NOMINMAX)
    endif()
    if(MINGW)
        target_link_options(lux_showcase_win PRIVATE -municode)
    endif()
    if(MSVC)
        target_compile_options(lux_showcase_win PRIVATE /W4 /WX /permissive- /utf-8)
        target_link_options(lux_showcase_win PRIVATE
            "/MANIFEST:EMBED"
            "/MANIFESTINPUT:${CMAKE_CURRENT_SOURCE_DIR}/assets/lux-ui-win.manifest"
        )
    else()
        target_compile_options(lux_showcase_win PRIVATE -Wall -Wextra -Wpedantic -Werror)
    endif()
endif()

if(LUX_UI_WIN_BUILD_TESTS)
    enable_testing()
    add_executable(test_lux_win_core tests/test_lux_win_core.cpp)
    target_link_libraries(test_lux_win_core PRIVATE lux_ui_win)
    if(MSVC)
        target_compile_options(test_lux_win_core PRIVATE /W4 /WX /permissive- /utf-8)
    else()
        target_compile_options(test_lux_win_core PRIVATE -Wall -Wextra -Wpedantic -Werror)
    endif()
    add_test(NAME lux_win_core_unit_tests COMMAND test_lux_win_core)
    add_executable(test_svg_path tests/test_svg_path.cpp)
    target_link_libraries(test_svg_path PRIVATE lux_ui_win)
    if(MSVC)
        target_compile_options(test_svg_path PRIVATE /W4 /WX /permissive- /utf-8)
    else()
        target_compile_options(test_svg_path PRIVATE -Wall -Wextra -Wpedantic -Werror)
    endif()
    add_test(NAME svg_path_tests COMMAND test_svg_path)
    add_executable(test_lux_win_v2 tests/test_lux_win_v2.cpp
        ../lux-ui-win-suite/src/lux_cmd_list_store.cpp
        ../lux-ui-win-suite/src/settings_pages.cpp
        ../lux-ui-win-suite/src/settings_d2d_builder.cpp
        ../lux-ui-win-suite/src/settings_ai_mcp_render.cpp
        ../lux-ui-win-suite/src/settings_pages_render.cpp
        ../lux-ui-win-suite/src/lux_render_bridge.cpp
    )
    target_link_libraries(test_lux_win_v2 PRIVATE lux_ui_win)
    target_include_directories(test_lux_win_v2 PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}/include
        ../lux-ui-win-suite/include
        ../lux-ui-win-suite/src
    )
    if(WIN32)
        target_compile_definitions(test_lux_win_v2 PRIVATE UNICODE _UNICODE WIN32_LEAN_AND_MEAN NOMINMAX)
    endif()
    if(MSVC)
        target_compile_options(test_lux_win_v2 PRIVATE /W4 /WX /permissive- /utf-8)
    else()
        target_compile_options(test_lux_win_v2 PRIVATE -Wall -Wextra -Wpedantic -Werror)
    endif()
    add_test(NAME lux_win_v2_tests COMMAND test_lux_win_v2)
endif()
