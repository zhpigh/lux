# `lux-ui-android` — Official Native Kotlin + Jetpack Compose UI Framework

Clean-room dual-licensed (**MIT / Apache-2.0**) native Android UI framework for the Sovereign Suite (`ori · emo · flx · mgo · sen · jvs · neo`). Zero WebView, zero GPL/AGPL, zero Material You purple/blue surface wash.

## Modules
- `:lux-ui` — Android library providing Layer 0 tokens, de-Materialized `LuxTheme`, adaptive `LuxShell` / `LuxSettingsShell`, 14 core Compose components, 7 universal settings screens, and 8 exclusive native business slots.
- `:lux-showcase` — Standalone native `LuxShowcaseActivity` demonstrating Dark/Light/System switching, Phone & Tablet/Foldable layouts, all 14 components, 7 settings screens, and 8 native slots.

## Architecture
- `tokens/LuxTokens.kt` + `theme/LuxTheme.kt`: Single Source of Truth for Dark (`#0A0A0A/#111111/#161616/#222224`), Light (`#FAFAFB/#F7F7F9/#FFFFFF`), `0.5.dp` hairlines, tabular numerals (`tnum`), and 120Hz critically-damped springs (`stiffness = 420f`, `dampingRatio = 0.88f`).
- `shell/LuxShell.kt` & `shell/LuxSettingsShell.kt`: Adaptive Phone (`< 600.dp`, native frameless top bar + monochrome bottom TabBar auto-hidden on modals) and Tablet/Foldable (`>= 600.dp`, `156.dp`/`72.dp` collapsible sidebar + centered `17.dp` collapsed theme cycle button + `184.dp` / `156–260.dp` draggable settings sidebar).
- `components/`: 14 core Compose components (`LuxCard`, `LuxSegmentedControl`, `LuxButton`, `LuxSwitch`, `LuxPopMenu`, `LuxModal`, `LuxBottomSheet`, `LuxTextInput`, `LuxStatusDot`, `LuxToast`, `LuxIcon`, `LuxBrandMotion`, `LuxDivider`/`LuxProgressBar`, `LuxBadge`/`LuxKeycap`/`LuxNumericText`).
- `settings/`: 7 universal settings screens (`General`, `AiModels`, `McpCli`, `Permissions`, `OpLog`, `Advanced`, `About`).
- `slots/`: 8 exclusive native slots (`MgoSurfaceMirrorSlot`, `JvsLiveUpdateCapsuleSlot`/`JvsFloatingOrb`, `LuxCameraQrSlot`, `FlxVpnRateSlot`, `OriImeCandidateSlot`, `SenNativeHostGlowSlot`, `EmoMessageFlowSlot`, `NeoSparklineFocusSlot`).

## Verification
```bash
ANDROID_HOME=~/Library/Android/sdk gradle :lux-ui:testDebugUnitTest :lux-showcase:assembleDebug
```
