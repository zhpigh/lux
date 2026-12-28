# lux-ui — 全系通用纯原生 UI 框架（Sovereign Suite Native UI Framework）

Zero WebView · Zero GPL/AGPL (Dual MIT / Apache-2.0) · 100% Design-Draft Parity · < 10 MB App Footprint.

## Architecture
- `tokens/` — Single Source of Truth `tokens.json` + official SVG icon manifest + zero-token codegen (`tools/codegen.py`) generating Swift / Rust / Kotlin / ArkTS / Linux constants & vector paths.
- `apple/` (`LuxUIApple`) — Swift Package (macOS AppKit + SwiftUI, iOS/iPadOS UIKit + SwiftUI) + `LuxShowcaseMac` / `LuxShowcaseIOS`.
- `windows/` (`lux-ui-win`) — Pure Rust native crate (WARP Direct2D `d3d10warp.dll` + DirectWrite + `Windows.UI.Composition` Mica + `PerMonitorV2` + `CreateMutexW` single-instance) + `lux-showcase-win`.
- `android/` (`lux-ui-android`) — Kotlin + Jetpack Compose (de-Materialized crisp Lux optics) + `lux-showcase-android`.
- `harmony/` (`lux-ui-harmony`) — ArkTS + ArkUI + `lux-showcase-harmony`.
- `linux/` (`lux-ui-linux`) — Native GTK4 / Rust (`flock` single-instance) + `lux-showcase-linux`.
- `contracts/` — Shared component API contracts, 7 universal settings templates, and 7-app exclusive native business slot interfaces.
