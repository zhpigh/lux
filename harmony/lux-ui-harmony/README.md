# `@lux-ui/harmony` — HarmonyOS NEXT Native ArkTS + ArkUI HAR

100% clean-room native HarmonyOS NEXT (Stage Model, API 12+) HAR package implementing the Sovereign Suite `lux-ui` visual standard (`jvs` high-acutance optics + Unified Component Metrics SSOT + 120Hz motion physics).

- **Dual License**: `MIT OR Apache-2.0` (zero GPL/AGPL)
- **Pure Native ArkTS + ArkUI**: Zero WebView / ArkWeb / Flutter / React Native / Electron
- **Layer 0 Zero Magic Numbers**: All colors, hairlines (`0.5vp`), radii, heights (`24/28/32/36vp`), sidebar metrics (`156/72vp`, `184/156-260vp`), typography, tabular numerals, icon geometry, and 120Hz spring motion come solely from `LuxTokens`.
- **HarmonyOS 3.5× DPR Anti-Bleed Guard**: Solid opaque main canvas (`#0A0A0A` / `#FAFAFB`) and 100% solid overlays (`#222224` / `#FFFFFF`) with opaque top-band protection.
- **4 Adaptive Form Factors**: Phone single-stack bottom bar, Foldable & Tablet dual-column rail, PC 2in1 resizable desktop sidebar (`156/72vp`) + resizable settings sidebar (`156-260vp`) with a persistent centered collapsed theme cycle button.

## Verification

```sh
python3 harmony/lux-ui-harmony/tests/verify_arkts_tokens.py
```
