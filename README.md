<div align="center">

# Lux UI

**Zero-WebView, Multi-Platform Official Native UI Framework.**

Optical precision meets native metal — one semantic token source compiled to Swift, C++20, Kotlin, ArkTS, and GTK4 with zero runtime abstraction penalty.

[**English**](README.md) · [**简体中文**](README.zh-CN.md)

[![License: MIT OR Apache-2.0](https://img.shields.io/badge/license-MIT%20OR%20Apache--2.0-111318.svg)](LICENSE-MIT)
[![Zero WebView](https://img.shields.io/badge/webview-0-111318.svg)](#measured-footprint--verification)
[![Zero GPL/AGPL](https://img.shields.io/badge/GPL%2FAGPL-0-111318.svg)](#license)
[![Platforms: 5](https://img.shields.io/badge/native%20targets-Apple%20%C2%B7%20Win11%20%C2%B7%20Android%20%C2%B7%20HarmonyOS%20%C2%B7%20Linux-111318.svg)](#platform-targets)

</div>

---

## Philosophy

Lux UI is engineered around a single restraint: **every platform speaks its own first-party native UI toolkit**, while **every pixel, hairline, surface, and spring derives from one semantic source of truth**.

- **Zero WebView, Zero Cross-Platform VM** — No Electron, no Flutter engine, no React Native bridge, no Slint runtime, and no embedded browser chrome.
- **High-Acutance Optical Discipline** — True neutral dark canvas (`#0A0A0A`), crisp alabaster light canvas (`#FAFAFB`), mandatory 100% opaque overlays (`#222224` / `#FFFFFF`), `0.5px` Retina hairlines, WCAG AAA high-contrast palettes, and 120 Hz critically damped springs.
- **Zero Magic Numbers** — Every color, spacing, radius, stroke, typography scale, and motion curve is generated from [`tokens/lux-tokens.json`](tokens/lux-tokens.json) and enforced by automated 0-Token QA gates.
- **Clean-Room Dual License** — 100% `MIT OR Apache-2.0` with zero GPL/AGPL dependencies.

---

## Platform Targets

| Platform | Native Stack | Module | Highlights |
| :--- | :--- | :--- | :--- |
| **Apple** (macOS / iOS / iPadOS) | Swift 5.9 · AppKit + SwiftUI / UIKit + SwiftUI | [`apple/LuxUIApple`](apple/LuxUIApple) · [`apple/LuxUISuite`](apple/LuxUISuite) | `NSVisualEffectView(.sidebar)` vibrancy, resizable sidebars, 6-state Floating Orb, Dynamic Island, 7 universal settings |
| **Windows 11** | C++20 · Win32 + WARP Direct2D + DirectWrite + `Windows.UI.Composition` Mica + **C ABI** | [`windows/lux-ui-win`](windows/lux-ui-win) · [`windows/lux-ui-win-suite`](windows/lux-ui-win-suite) | `PerMonitorV2` HiDPI, `CreateMutexW` single-instance, zero-allocation render command list, direct C ABI for Rust / C++ cores |
| **Android** | Kotlin · Jetpack Compose (de-Materialized) | [`android/lux-ui-android`](android/lux-ui-android) | Zero Material You surface wash, adaptive Phone / Foldable / Tablet `LuxShell`, monochrome system bars, 120 Hz springs |
| **HarmonyOS NEXT** | ArkTS · ArkUI Stage Model (API 12+) | [`harmony/lux-ui-harmony`](harmony/lux-ui-harmony) | `@lux-ui/harmony` HAR, 3.5× DPR anti-bleed guard, 4 form factors (Phone / Foldable / Tablet / PC 2-in-1) |
| **Linux** | Native GTK4 · C11 ABI | [`linux/lux-ui-linux`](linux/lux-ui-linux) | Generated GTK4 CSS provider, `GtkPaned` sidebars, `flock` + Unix socket single-instance, StatusNotifierItem D-Bus tray |

---

## Layer 0: Single Semantic Abstraction

[`tokens/lux-tokens.json`](tokens/lux-tokens.json) is the sole visual and geometric source of truth. Change one semantic value, run codegen, and all five native platforms update in lockstep with zero numeric drift.

```text
tokens/lux-tokens.json + tokens/icons-manifest.json
                        │
          python3 tools/codegen.py  (0-Token, pure stdlib, deterministic)
                        │
   ┌────────────────────┼────────────────────┬────────────────────┬────────────────────┐
   ▼                    ▼                    ▼                    ▼                    ▼
Swift                C++20                Kotlin               ArkTS              C11 + CSS
LuxTokens.swift      lux_tokens.hpp       LuxTokens.kt         LuxTokens.ets      lux_tokens.h/.css
```

### Extensible 6-Tier `formFactors` Density Matrix

A single design language scales seamlessly from wrist to living room via the `formFactors` matrix defined in [`tokens/lux-tokens.json`](tokens/lux-tokens.json):

| Form Factor | Input Mode | Font Scale | Min Target | Spacing | Radius | Focus Ring | Motion Scale (Cap) | OLED Canvas |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `watch` | `crown` | `0.90×` | `44 px` | `0.75×` | `1.25×` | `2.0 px` | `0.70×` (`160 ms`) | Yes (`#000000`) |
| `phone` | `touch` | `1.05×` | `44 px` | `1.00×` | `1.15×` | `2.0 px` | `1.00×` (`320 ms`) | No |
| `tablet` | `splitTouch` | `1.00×` | `40 px` | `1.05×` | `1.05×` | `2.0 px` | `1.00×` (`320 ms`) | No |
| `desktop` | `pointer` | `1.00×` | `28 px` | `1.00×` | `1.00×` | `2.0 px` | `1.00×` (`320 ms`) | No |
| `tv` | `remoteFocus` | `1.50×` | `64 px` | `1.50×` | `1.35×` | `3.0 px` | `1.15×` (`350 ms`) | No |
| `extensionMenubar` | `compactPointer` | `0.92×` | `24 px` | `0.85×` | `0.90×` | `1.5 px` | `0.85×` (`220 ms`) | No |

### Automated 0-Token QA Gates

Every commit is guarded by pure-Python (zero external dependency) verification gates executing in `< 3 s`:

1. **Zero Magic Numbers** (`qa/check_zero_magic_numbers.py`) — Blocks hardcoded hex literals, platform RGB constructors, legacy grey-fog values, and forbidden cursors outside token layers.
2. **5-Platform Token Parity** (`qa/check_tokens_parity.py`) — Verifies exact color, hairline (`0.5 px`), control height (`24 / 28 / 32 px`), sidebar geometry (`156 / 72 px`, `184 / 156–260 px`), and opaque overlay parity across all 5 targets.
3. **Repository Hygiene** (`qa/check_repo_hygiene.py`) — Enforces `≤ 400` lines per source file, `0` GPL/AGPL licenses or dependencies, and `0` forbidden non-native framework residues.

---

## Measured Footprint & Verification

All figures below are directly measured from local release / verification builds in this repository:

| Target | Artifact / Suite | Measured Size | Verification Status | License |
| :--- | :--- | :---: | :--- | :--- |
| **Apple** | `LuxUIApple` Release (`LuxShowcaseMac` + `LuxCore`) | **`2.5 MB`** | Unit tests green · `swiftc` headless typecheck green | MIT / Apache-2.0 |
| **Windows 11** | `lux-ui-win` PE32+ Showcase binary | **`121 KB`** | C++20 + C ABI unit tests green · `clang++ -Werror` green | MIT / Apache-2.0 |
| **Android** | `lux-ui-android` Release APK (R8 Full Mode, `arm64-v8a`, zero Material3) | **`0.973 MiB` (`996 KB`)** | 16/16 Gradle JVM unit tests green · R8 verified | MIT / Apache-2.0 |
| **HarmonyOS NEXT** | `@lux-ui/harmony` HAR (`lux-ui-harmony`) | Source HAR | ArkTS token & parity tests green · zero `: any` | MIT / Apache-2.0 |
| **Linux** | `lux-ui-linux` GTK4 + C11 library & showcase | Native C11 | Core & C11 `-Wall -Wextra -Werror` tests green | MIT / Apache-2.0 |
| **Layer 0 & Contracts** | Codegen + Contracts + QA Suite | Pure stdlib | `codegen.py --check`, `test_codegen.py`, `validate_contracts.py` & `tokens_parity` green | MIT / Apache-2.0 |

---

## Minimal Integration Examples

### 1. Apple — Swift (macOS / iOS / iPadOS)

Add `apple/LuxUIApple` as a Swift Package dependency (`LuxTokens`, `LuxCore`):

```swift
import LuxCore
import LuxTokens
import SwiftUI

@main
struct MinimalLuxMacApp: App {
    @StateObject private var themeController = LuxThemeController()
    @State private var selectedNav = "home"
    @State private var sidebarWidth: CGFloat = LuxMetrics.sidebarExpandedWidth
    @State private var collapsed = false

    var body: some Scene {
        WindowGroup {
            LuxSidebarShell(
                beast: .jvs,
                brandTitle: "Lux",
                items: [LuxSidebarNavItem(id: "home", title: "Workspace", systemImage: "square.grid.2x2")],
                selectedItemID: $selectedNav,
                appearanceMode: $themeController.appearanceMode,
                sidebarWidth: $sidebarWidth,
                isCollapsed: $collapsed,
                isSettingsSelected: false,
                onFeedbackTap: {},
                onSettingsTap: {}
            ) {
                Text("100% Native · 0 WebView")
            }
            .luxThemeRoot(themeController)
        }
        .windowStyle(.hiddenTitleBar)
    }
}
```

### 2. Windows 11 — C++20 & Stable C ABI (Rust / C++ FFI Ready)

Build `windows/lux-ui-win` with CMake, then link either the C++20 headers or the flat C ABI (`lux_ui_win.h`):

```c
#include "lux_ui_win.h"

int main(void) {
    bool already_running = false;
    LuxSingleInstanceHandle *guard = lux_single_instance_acquire(LUX_BRAND_JVS, &already_running);
    if (already_running) return 0;

    LuxWindowConfigC cfg = {
        .brand = LUX_BRAND_JVS,
        .theme_mode = LUX_THEME_SYSTEM,
        .direction = LUX_DIR_LTR,
        .title_utf8 = "Lux Win11",
        .width = 900,
        .height = 600,
        .enable_mica = true,
        .enable_tray = true,
    };
    LuxWindowHandle *win = lux_window_create(&cfg);
    int32_t code = lux_window_run_loop(win);
    lux_window_destroy(win);
    lux_single_instance_release(guard);
    return code;
}
```

### 3. Android — Kotlin + Jetpack Compose

Include `:lux-ui` from `android/lux-ui-android`:

```kotlin
import androidx.compose.runtime.*
import com.lux.ui.components.*
import com.lux.ui.shell.*
import com.lux.ui.theme.*

@Composable
fun MinimalLuxAndroidApp() {
    var mode by remember { mutableStateOf(LuxAppearanceMode.SYSTEM) }
    var activeNav by remember { mutableStateOf("home") }

    LuxTheme(appearanceMode = mode) {
        LuxShell(
            product = LuxBrandProduct.JVS,
            navItems = listOf(LuxNavItem("home", "Workspace", LuxIconGlyph.HOME)),
            selectedNavId = activeNav,
            onSelectNav = { activeNav = it },
            appearanceMode = mode,
            onAppearanceChange = { mode = it },
            onOpenFeedback = {},
            onOpenSettings = {}
        ) {
            LuxButton(label = "Continue", variant = LuxButtonVariant.PRIMARY, onClick = {})
        }
    }
}
```

### 4. HarmonyOS NEXT — ArkTS + ArkUI (`@lux-ui/harmony`)

Depend on the HAR package in `harmony/lux-ui-harmony`:

```ts
import {
  LuxButton,
  LuxCard,
  LuxThemeMode,
  resolveLuxHairlineWidth,
  resolveLuxPalette
} from '@lux-ui/harmony';

@Entry
@Component
struct MinimalLuxHarmonyPage {
  @State private themeMode: LuxThemeMode = 'dark';

  build() {
    const palette = resolveLuxPalette(this.themeMode, true, 'standard');
    Column({ space: 16 }) {
      LuxCard({ palette, hairline: resolveLuxHairlineWidth('standard') }) {
        LuxButton({ label: 'Continue', variant: 'primary', palette, onTap: () => {} })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(palette.bgCanvas)
  }
}
```

### 5. Linux — Native GTK4 & C11 ABI

Build `linux/lux-ui-linux` with CMake or Meson and link `lux_ui_linux`:

```c
#include "lux_ui_linux.h"

int main(void) {
    LuxTokenSet tokens = lux_tokens_resolve(LUX_THEME_DARK, true, 2);
    LuxShellState shell;
    lux_linux_shell_init(&shell, false);

    size_t css_len = lux_linux_theme_generate_css(&tokens, NULL, 0);
    /* In a GTK4 activate callback:
     *   lux_linux_theme_apply_gtk(gdk_display_get_default(), &tokens);
     *   GtkWidget *root = lux_linux_shell_create_gtk(&shell, &tokens, sidebar, main_pane);
     */
    return css_len > 0 ? 0 : 1;
}
```

---

## Repository Structure

```text
lux-ui/
├── tokens/
│   ├── lux-tokens.json        # Layer 0 semantic SSOT (palettes, metrics, motion, 6 formFactors)
│   ├── icons-manifest.json    # Official monochrome SVG vector paths
│   └── generated/             # Deterministic codegen outputs (apple, windows, android, harmony, linux)
├── tools/
│   ├── codegen.py             # 0-Token multi-platform generator (--check for CI)
│   └── test_codegen.py        # Parity, WCAG AAA contrast, line-limit & headless compiler suite
├── contracts/
│   ├── SHELL_AND_COMPONENTS.md    # LuxAppShell + 14 core component API contracts
│   ├── UNIVERSAL_SETTINGS_7.md    # 7 data-driven universal settings page schemas
│   ├── EXCLUSIVE_SLOTS_7APPS.md   # 54 native business slot lifecycle contracts
│   ├── schema/                    # Machine-readable JSON Schemas
│   └── validate_contracts.py      # Contract schema validator
├── apple/                     # LuxUIApple + LuxUISuite (Swift / AppKit / UIKit / SwiftUI)
├── windows/                   # lux-ui-win + lux-ui-win-suite (C++20 / Win32 / Direct2D / C ABI)
├── android/                   # lux-ui-android (Kotlin / Jetpack Compose)
├── harmony/                   # lux-ui-harmony (@lux-ui/harmony ArkTS / ArkUI HAR)
├── linux/                     # lux-ui-linux (GTK4 / C11 ABI / CMake & Meson)
└── qa/
    ├── check_zero_magic_numbers.py
    ├── check_tokens_parity.py
    ├── check_repo_hygiene.py
    └── run_all_gates.py       # Master 0-Token QA runner (< 3 s)
```

---

## Quick Verification

```sh
# 1. Verify deterministic token codegen (0 drift across 5 targets)
python3 tools/codegen.py --check
python3 tools/test_codegen.py

# 2. Validate machine-readable component, settings & slot contracts
python3 contracts/validate_contracts.py

# 3. Run all 0-Token QA gates (zero magic numbers, parity, hygiene)
python3 qa/run_all_gates.py --summary-only
```

---

## License

Dual-licensed under either of:

- **MIT License** ([LICENSE-MIT](LICENSE-MIT))
- **Apache License, Version 2.0** ([LICENSE-APACHE](LICENSE-APACHE))

at your option. Zero GPL or AGPL components.
