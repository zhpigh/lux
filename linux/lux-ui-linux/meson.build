# SPDX-License-Identifier: MIT OR Apache-2.0
# Copyright (c) 2026 Lux UI Contributors
# Clean-room Meson build definition for lux-ui-linux (GTK4 C11 v2.0)

project('lux-ui-linux', 'c',
  version: '2.0.0',
  license: 'MIT OR Apache-2.0',
  default_options: ['c_std=c11', 'warning_level=2', 'werror=true']
)

cc = meson.get_compiler('c')
m_dep = cc.find_library('m', required: false)

inc = include_directories('include', '../../tokens/generated/linux')

gtk4_dep = dependency('gtk4', version: '>= 4.12', required: false)
webkit_dep = dependency('webkitgtk-6.0', required: false)

c_args = ['-Wno-overlength-strings']
deps = [m_dep]

if gtk4_dep.found()
  c_args += ['-DLUX_HAS_GTK4=1']
  deps += [gtk4_dep]
  if webkit_dep.found()
    c_args += ['-DLUX_HAS_WEBKITGTK=1']
    deps += [webkit_dep]
  endif
endif

lux_sources = files(
  'src/lux_gtk_svg.c',
  'src/lux_gtk_svg_cairo.c',
  'src/lux_gtk_theme.c',
  'src/lux_gtk_shell.c',
  'src/lux_gtk_host.c',
  'src/lux_gtk_components.c',
  'src/lux_gtk_controls.c',
  'src/lux_gtk_overlays.c',
  'src/lux_gtk_widgets_extra.c',
  'src/lux_gtk_widgets_data.c',
  'src/lux_gtk_settings.c',
  'src/lux_gtk_settings_pages.c',
  'src/lux_gtk_slots.c',
)

lux_lib = static_library('lux_ui_linux',
  lux_sources,
  include_directories: inc,
  dependencies: deps,
  c_args: c_args,
)

lux_dep = declare_dependency(
  link_with: lux_lib,
  include_directories: inc,
  dependencies: deps,
  compile_args: c_args,
)

executable('lux_showcase_linux',
  'examples/lux_showcase_linux.c',
  dependencies: [lux_dep],
)

test_core = executable('test_lux_linux_core',
  'tests/test_lux_linux_core.c',
  dependencies: [lux_dep],
)
test('lux_linux_core', test_core)
