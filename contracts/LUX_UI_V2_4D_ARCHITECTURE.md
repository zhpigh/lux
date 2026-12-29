# `lux-ui v2.0` Four-Dimensional Architecture Contract

> **License**: Dual-licensed under `MIT OR Apache-2.0`. Zero GPL / AGPL dependencies.  
> **Single Source of Truth**: `tokens/lux-tokens.json` (mirrored byte-identically to `tokens/tokens.json`), `tokens/icons-manifest.json`, and `tokens/i18n-universal.json`.  
> **Products Served**: `ori · emo · flx · mgo · sen · jvs · neo` (plus `mgo-mirror` brand asset).  
> **Zero-Magic-Numbers Law**: Native components across all 6 runtimes consume ONLY generated constants derived from `tokens/lux-tokens.json`, `tokens/icons-manifest.json`, and `tokens/i18n-universal.json`.

---

## 1. Four Orthogonal Environment Axes

All 22 adaptive shared components, 7 universal settings pages, and 54 product-exclusive slots read **four orthogonal environment objects** rather than branching on ad-hoc `#if os(...)` or hardcoded platform assumptions:

| Axis | Contract Fields | Purpose |
| :--- | :--- | :--- |
| **`LuxThemeEnv`** | `themeMode: system \| light \| dark`<br>`resolvedTheme: light \| dark`<br>`contrastMode: standard \| high`<br>`reducedMotion: bool`<br>`surfaceProfile: standard \| oledBlack \| livingRoomDark` | Decouples palette selection (`dark`, `light`, `darkHighContrast`, `lightHighContrast`, `oledWatch`), contrast boost, reduced-motion clamping, and display optics across desktop, mobile, OLED wearables, and 10-foot TVs. |
| **`LuxLocaleEnv`** | `localeCode` (30 locales: `system` + 26 LTR + 3 RTL)<br>`bcp47Tag`<br>`direction: ltr \| rtl`<br>`strings: LuxStrings` (`default \| compact \| wrist`)<br>`bidiIsolateLtr(text)` | Guarantees `<16ms` live locale switching, full-window RTL mirroring, explicit `mirrorInRtl` icon flipping, length-tiered copy, and BiDi isolation for numbers/URLs/codes. |
| **`LuxDeviceEnv`** | `formFactor: desktop \| tablet \| phone \| watch \| tv \| browser`<br>`inputModality: pointer \| touch \| hybrid \| crown \| dpad \| gaze`<br>`densityTier: compact \| comfortable \| tenFoot \| wrist`<br>`viewportPt`, `isLandscape`, `safeAreaInsets`, `overscanInsets`, `keyboardHeight`, `displayScale` | Adapts shell navigation, popovers/sheets, hit targets, focus rings, overscan margins, and typography scale cleanly without modifying component call sites. |
| **`LuxHostBridge`** | `windowChrome`, `systemBars`, `singleInstance`, `focusEngine`, `trayOrDock`, `liveCompanion`, `haptics`, `imeAdapter` | Isolates OS-specific chrome, backdrop material, single-instance wakeup, tray/menu-bar popover, Live Activity/Dynamic Island/Watch Complication, and IME adapters. |

---

## 2. Multi-Theme & Optical Invariants (5 Palettes × 3 Surface Profiles)

### 2.1 Five Semantic Palettes
1. **`dark`** (`standard` dark): `bgCanvas #0A0A0A`, `bgSidebar #111111`, `bgCard #161616`, `bgCardSecondary #1F1F1F`, `bgTrack #0E0E0E`, `bgElevated #222224`, `segThumb #2A2A2A`, `textPrimary #F5F5F5`, `textSecondary #B5B5B5`, `textMuted #888888`. Pure achromatic neutral ramp (`R == G == B`) — banned legacy grey-fog colors (`#1F2021`, `#181818`, `#090A0C`) are strictly prohibited.
2. **`light`** (`standard` light): `bgCanvas #FAFAFB`, `bgCanvasMobileGroup #F7F7F9`, `bgSidebar #F6F7F9`, `bgCard #FFFFFF`, `bgCardSecondary #F4F5F8`, `bgTrack #ECEEF2`, `bgElevated #FFFFFF`, `segThumb #FFFFFF`, `textPrimary #0F1115`, `textSecondary #454B54`, `textMuted #68707C`.
3. **`darkHighContrast`** (WCAG AAA `>= 14:1` primary text): `bgCanvas #000000`, `bgCard #121212`, `bgElevated #1A1A1C`, `textPrimary #FFFFFF`, high-visibility borders (`>= 1.5px`).
4. **`lightHighContrast`** (WCAG AAA `>= 14:1` primary text): `bgCanvas #FFFFFF`, `bgCard #FFFFFF`, `bgElevated #FFFFFF`, `textPrimary #000000`, high-visibility borders (`>= 1.5px`).
5. **`oledWatch`** (`oledBlack` wearable & Live Companion): `bgCanvas #000000` (zero light bleed), `bgCard #161616`, `bgElevated #222224`, `textPrimary #F5F5F5`, large corner radii (`>= 20pt`), zero heavy drop shadows.

### 2.2 Material & Overlay Laws
- **Translucent Material (`translucentMicaVibrancy`)**: Allowed ONLY on `sidebar` and `settingsSidebar` (macOS `NSVisualEffectView.Material.sidebar` + tint calibration; Win11 Mica `DWMSBT_MAINWINDOW`). Falls back cleanly to solid `bgSidebar` when Reduce Transparency is active.
- **Mandatory Opaque Solid (`mandatoryOpaqueSolid`)**: Enforced on `mainCanvas`, `popMenu`, `modal`, `sheet`, `toast`, and `dynamicIsland` (`minOpacity == 1.0`, `minAncestorOpacity == 1.0`, `allowBackdropBlur == false`). Overlays must render in a top-level portal/overlay layer immune to ancestor opacity poisoning.
- **Retina Hairlines & Segmented Control**: `hairline2x = 0.5px` (`>= 2x`), `hairline1x = 1.0px` (`< 2x`); TV `livingRoomDark` enforces `>= 1.0px` minimum stroke for 10-foot legibility. `LuxSegmentedControl` is locked to `28px` height, `0.5px` outer border, and `0px` inner thumb border.

### 2.3 Switch Dual-Semantics Contract
`LuxSwitch` MUST explicitly select one of two semantic tones (never painting every dark-mode switch green):
- **`monochrome` (default — ~90% of switches: settings rows, rules, toggles)**:
  - Dark: ON track `#F5F5F5` / knob `#0A0A0A`; OFF track `rgba(255, 255, 255, 0.22)` / knob `#9A9A9A`.
  - Light: ON track `#111318` / knob `#FFFFFF`; OFF track `rgba(15, 23, 42, 0.18)` / knob `#FFFFFF`.
- **`semanticGreen` (primary master service switch ONLY — e.g. VPN / Proxy / Spatial master power)**:
  - Dark & Light: ON track `#30D158` / knob **always `#FFFFFF`**; OFF follows the palette's standard OFF track/knob.

### 2.4 Direct2D & Cross-Platform Corner Radius Clamping
Every rounded-rectangle primitive (especially Windows C++20 `D2D1_ROUNDED_RECT` and pill capsules passing `radiusPill = 9999`) MUST clamp corner radius before submission:
```text
clampedRadius(r, w, h) = max(0, min(r, min(w, h) * 0.5))
```
This eliminates Direct2D ellipse/needle distortion on pills, switches, progress bars, and compact badges.

### 2.5 Windows 11 24H2 Mica Anti-Black-Screen & Privacy Exclusion Contract
Windows C++20 hosts (`Win32 + Direct2D + DirectWrite + Windows.UI.Composition`) MUST synchronize theme and backdrop atomically (`< 16ms`, zero cold-start flash):
1. Apply `DWMWA_USE_IMMERSIVE_DARK_MODE` and `DWMWA_SYSTEMBACKDROP_TYPE = DWMSBT_MAINWINDOW` (`DWMWCP_ROUND`) before first visible frame.
2. Extend glass via `DwmExtendFrameIntoClientArea` (`{-1, -1, -1, -1}` or sidebar inset) paired with a `DirectComposition` premultiplied-alpha `DXGI_ALPHA_MODE_PREMULTIPLIED` SwapChain so Mica remains visible under sidebar surfaces while `mainCanvas` clears to opaque `#0A0A0A` / `#FAFAFB`.
3. When privacy capture exclusion is requested on **Windows 11 24H2+**, prefer **`SetWindowExclusionList`** (gracefully falling back to `SetWindowDisplayAffinity(hwnd, WDA_EXCLUDEFROMCAPTURE)` on earlier Win11 builds) so Mica surfaces never collapse to a dead black rectangle or leak through capture composition.

---

## 3. Multi-Language, RTL & BiDi Isolation Contract

### 3.1 Single-Source Universal Dictionary (`tokens/i18n-universal.json`)
- **30 Locales**: `system` + 26 LTR (`zh-Hans`, `zh-Hant`, `en`, `ja`, `ko`, `fr`, `de`, `es`, `pt-BR`, `it`, `nl`, `ru`, `uk`, `pl`, `tr`, `hi`, `th`, `vi`, `id`, `ms`, `sv`, `da`, `nb`, `fi`, `cs`, `el`, with legacy aliases `zh-CN`/`zh-TW`/`pt` normalized transparently) + 3 RTL (`ar`, `fa`, `he`).
- **Length Tiers**: Every key provides `default` (desktop/tablet/browser) and optional `compact` (phone narrow tabs) and `wrist` (watch ultra-short 2–4 char labels) so translated strings never clip or overflow.
- **Deterministic Fallback Order**: `locale -> en -> key`. Fallback to Chinese is strictly forbidden.
- **Zero Engineering Jargon**: Public UI strings MUST NOT contain implementation terms (`WebView2`, `WS_EX_NOACTIVATE`, `HKCU Run`, `Named Pipe`, `telemetry`, `遥测`, `0ms 热切`, `RTL 镜像`, `Direct2D`, `Electron`, `daemon`, `守护进程`).

### 3.2 Full-Window RTL & BiDi Safety
- **Spatial Mirroring**: Sidebar, tablet rail, TV rail, and settings sidebar move to the right edge; Master-Detail columns swap; macOS traffic lights mirror top-right (`close` rightmost); Win11/Linux caption buttons `[× □ —]` mirror top-left; `LuxResizer` drag delta negates; `LuxSwitch`, `LuxSegmentedControl`, and `LuxProgressBar` mirror directionally.
- **Icon `mirrorInRtl` Metadata**: Every icon in `tokens/icons-manifest.json` declares `"mirrorInRtl": true | false`. Renderers apply `scale(-1, 1)` around the icon center in RTL ONLY when `mirrorInRtl == true` (directional glyphs: `back`, `forward`, `chevronLeft`, `chevronRight`, `sidebarCollapse`, `send`, `reply`, `undo`, `redo`, `externalLink`). Brand spirits, third-party logos, flags, checkmarks, gears, clocks, search, and shields are always `mirrorInRtl: false`.
- **Dynamic Text Shaping**: Windows DirectWrite MUST resolve locale dynamically from `LuxLocaleEnv.bcp47Tag` (never hardcoded `L"zh-CN"`) with `DWRITE_READING_DIRECTION_RIGHT_TO_LEFT` and trailing ellipsis trimming.
- **BiDi LTR Isolation (`bidiIsolateLtr`)**: Wrap technical tokens — URLs, IPs, transfer rates (`14.6 MB/s`), compact numerals (`50K`), versions, and pairing codes — in Unicode FSI/LRI isolation (`\u2066...\u2069`) with `tabular-nums` so RTL paragraphs never split `50K` or misalign URLs.

---

## 4. Multi-Device & Input Modality Matrix (6 Form Factors × 6 Modalities)

| Form Factor | Modality | Key Metric Invariants (from `tokens/lux-tokens.json`) | Navigation & Overlay Pattern |
| :--- | :--- | :--- | :--- |
| **`desktop`** | `pointer` | Sidebar `156/72` (`118..240`, snap `<96`); settings `184` (`156..260`, emo `204`); tray `332`; orb `48`; modal `460`; cmdk `600`; drawer `320..420`; resizer hit `6` (`ew-resize`) | Full-bleed draggable titlebar; locked footer `feedback -> settings -> [sys\|light\|dark]`; opaque top-caret `LuxPopMenu` |
| **`tablet`** | `hybrid` | Rail `72`; master-detail breakpoint `900`; form sheet `540`; settings `184`; touch min `44`; popover max `320` | Fixed `72pt` icon rail; landscape `>=900pt` Master-Detail SplitView; true anchored overlay Popover (never inline) |
| **`phone`** | `touch` | Tab bar `52`; tab icon optical/frame `22`; tab label `10.5`; item gap `3`; inset grouped row min `52`; sheet handle `36×4`; sheet top radius `20`; large title `28`; min input font `16` | Large Title header + neutral SVG bottom tab bar (auto-hidden on push/sheet/IME); all menus degrade to Bottom Sheet with `0px` IME docking; Inset Grouped settings root |
| **`watch`** | `crown` | Min tap `44`; card radius `20`; body `15`; title `17`; round safe inset `18`; rect safe inset `8`; `oledBlack` surface | Single-column crown-scrollable stack on `#000000`; full-screen dual-pill confirmation cards; zero PopMenus |
| **`tv`** | `dpad` | Overscan `5%` H/V; rail collapsed `84` / expanded `280`; focus ring `2px`; focus scale `1.04×`; min body `24`; row height `72`; card radius `16` | Native Focus Engine spatial navigation; expandable left focus rail + horizontal shelves; QR-code pairing (`LuxQrCode`), zero remote-typed passwords |
| **`browser`** | `pointer` / `touch` | Responsive breakpoints: `phoneMax 599`, `tabletMin 600`, `tabletMax 1119`, `desktopMin 1120`, `tvMin 1600`; extension popup `360` (`320..400`), side panel `320..420`, `shadowDomIsolated: true` | Zero-dependency CSS Variables (`:root, :host` for Shadow DOM zero-leak extensions) + TS + Web Components; native Popover API / top-layer `<dialog>`, `:dir(rtl)`, `prefers-color-scheme`, `prefers-contrast` |

`gaze` is reserved in `LuxInputModality` for spatial-computing extensions without breaking enum compatibility.

---

## 5. Six Official Runtimes & Codegen Contract

`tools/codegen.py` deterministically emits all 6 official runtimes from `tokens/` (`--check` verifies zero drift):

| Runtime | Language / Stack | Generated Artifacts under `tokens/generated/` |
| :--- | :--- | :--- |
| **Apple** | Swift (`SwiftUI / AppKit / UIKit`) | `apple/LuxTokens.swift`, `apple/LuxIconCatalog.swift`, `apple/LuxStrings.swift` |
| **Windows** | C++20 (`Win32 + Direct2D + DirectWrite + Mica`, C ABI to Rust) | `windows/lux_tokens.hpp`, `windows/lux_icon_tokens.hpp`, `windows/lux_strings.hpp` |
| **Android** | Kotlin + Jetpack Compose (`0 Material3`) | `android/LuxTokens.kt`, `android/LuxIconCatalog.kt`, `android/LuxStrings.kt` |
| **HarmonyOS** | ArkTS + ArkUI (strict mode, zero untyped literals) | `harmony/LuxTokens.ets`, `harmony/LuxIconCatalog.ets`, `harmony/LuxStrings.ets` |
| **Linux** | C11 + GTK4 + Cairo (`LGPL` dynamic link only) | `linux/lux_tokens.h`, `linux/lux_tokens.css`, `linux/lux_icon_tokens.h`, `linux/lux_strings.h` |
| **Browser / Web** | Zero-dependency CSS + TypeScript | `web/lux-tokens.css`, `web/lux-tokens.ts`, `web/lux-icons.ts`, `web/lux-strings.ts` |

---

## 6. Six Hard QA Gates (`qa/run_all_gates.py`)

| Gate | Script | Enforced Invariant |
| :--- | :--- | :--- |
| **G1** | `qa/check_zero_magic_numbers.py` | Zero scattered hex/RGB/rgba color literals, banned legacy grey-fog hexes, or `col-resize` cursors in component sources. |
| **G2** | `qa/check_tokens_parity.py` | 100% numeric & color parity across `lux-tokens.json` and all generated runtime outputs, including 100% opaque overlays. |
| **G3** | `qa/check_repo_hygiene.py` | Every hand-written source file `<= 400` lines; zero GPL/AGPL headers/deps; zero WebView/Electron/Flutter/RN/Slint residues outside the `sen` content slot (and Web runtime). |
| **G4** | `qa/check_no_hardcoded_ui_strings.py` | Zero hardcoded CJK/UI strings or banned engineering jargon outside `tokens/generated/` and unit tests. |
| **G5** | `qa/check_no_stick_figure_icons.py` | Zero hand-drawn primitive icon catalogs (`drawLine`/`drawCircle` icon drawers, raw `Image(systemName:)` in `LuxIcon`, etc.) outside official SVG path engines. |
| **G6** | `qa/check_visual_proof_matrix.py` | Validates the required Wave-1 `10 (OS × Device) × 6 states = 60` (and Wave-2 Browser/Watch/TV) 2× Retina Showcase PNGs under `qa/visual-proofs/`. |
