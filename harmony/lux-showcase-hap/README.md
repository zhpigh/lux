# `lux-showcase-hap` — HarmonyOS NEXT Stage HAP Host for 3-HVD Capture

Minimal runnable Stage HAP (`com.sovereign.lux.showcase`) hosting `@lux-ui/harmony`'s `LuxShowcasePage` across **Phone** (`Pura 90`), **Tablet** (`MatePad Pro`), and **PC 2in1** (`MateBook Pro`).

## 1. Install Local HAR Dependency & Assemble HAR + HAP

```sh
cd harmony/lux-showcase-hap
ohpm install

# Assemble shared HAR (@lux-ui/harmony)
hvigorw assembleHar --mode module -p module=lux_ui_harmony@default -p product=default --no-daemon

# Assemble Stage HAP (entry)
hvigorw assembleHap --mode module -p module=entry@default -p product=default --no-daemon
```

Output HAP path (unsigned debug):
`harmony/lux-showcase-hap/entry/build/default/outputs/default/entry-default-unsigned.hap`

> Sign with your HarmonyOS signing profile (`build-profile.json5` `signingConfigs`) before installing onto physical / cloud HVD devices (`entry-default-signed.hap`).

## 2. Deterministic 3-HVD × 6-State Capture Matrix (`win-test`)

`EntryAbility` uses `launchType: "singleton"` and calls `applyLuxCaptureWantParameters(want.parameters)` in both `onCreate` and `onNewWant`, so each `hdc aa start` switches device form factor and Gate-6 state cleanly in place without restarting:

```sh
# Install signed HAP once per HVD
hdc -t <device_id> install entry-default-signed.hap

# Capture all 6 states on a given HVD:
#   Pura 90      -> FORM=phone   OUT_DIR=qa/visual-proofs/harmony-phone
#   MatePad Pro  -> FORM=tablet  OUT_DIR=qa/visual-proofs/harmony-tablet
#   MateBook Pro -> FORM=pc2in1  OUT_DIR=qa/visual-proofs/harmony-pc
for STATE in dark-zh light-zh dark-en light-en dark-ar-rtl settings-dark; do
  hdc -t <device_id> shell aa start -a EntryAbility -b com.sovereign.lux.showcase \
    --ps luxFormFactor "$FORM" --ps luxState "$STATE"
  sleep 1
  hdc -t <device_id> shell snapshot_display -f "/data/local/tmp/${STATE}.jpeg"
  hdc -t <device_id> file recv "/data/local/tmp/${STATE}.jpeg" "${OUT_DIR}/${STATE}.jpeg"
done
```

Optional Want parameters:
- `--ps luxSettingsTab general|aiModels|mcpCli|permissions|opLog|advanced|about`
- `--pb luxPhoneSettingsDetail true|false`
