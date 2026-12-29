/**
 * EntryAbility.ets — Stage Model UIAbility Host for @lux-ui/harmony 3-HVD Capture.
 *
 * Forwards Want parameters in both onCreate and onNewWant to AppStorage via
 * applyLuxCaptureWantParameters() so `hdc aa start` switches formFactor and
 * captureState instantaneously on live singleton instances without restarting.
 *
 * License: MIT OR Apache-2.0
 */

import AbilityConstant from '@ohos.app.ability.AbilityConstant';
import UIAbility from '@ohos.app.ability.UIAbility';
import Want from '@ohos.app.ability.Want';
import window from '@ohos.window';
import {
  applyLuxCaptureWantParameters,
  LUX_DARK_PALETTE,
  LUX_LIGHT_PALETTE,
  LuxColorPalette,
  LuxResolvedAppearance,
  syncLuxHarmonyWindowChrome
} from '@lux-ui/harmony';

export default class EntryAbility extends UIAbility {
  private lastAppearance: LuxResolvedAppearance = 'dark';

  private resolveAppearanceFromWant(want: Want): LuxResolvedAppearance {
    const params: Record<string, Object> | undefined = want.parameters;
    if (params !== undefined) {
      const stateVal: Object | undefined = params['luxState'];
      if (stateVal === 'light-zh' || stateVal === 'light-en') {
        return 'light';
      }
      if (typeof stateVal === 'string') {
        return 'dark';
      }
    }
    return this.lastAppearance;
  }

  private applyWantAndSyncChrome(want: Want): void {
    applyLuxCaptureWantParameters(want.parameters);
    this.lastAppearance = this.resolveAppearanceFromWant(want);
    const palette: LuxColorPalette = this.lastAppearance === 'light'
      ? LUX_LIGHT_PALETTE
      : LUX_DARK_PALETTE;
    syncLuxHarmonyWindowChrome(this.context, this.lastAppearance, palette);
  }

  onCreate(want: Want, _launchParam: AbilityConstant.LaunchParam): void {
    applyLuxCaptureWantParameters(want.parameters);
    this.lastAppearance = this.resolveAppearanceFromWant(want);
  }

  onNewWant(want: Want, _launchParam: AbilityConstant.LaunchParam): void {
    this.applyWantAndSyncChrome(want);
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    try {
      const mainWindow: window.Window = windowStage.getMainWindowSync();
      mainWindow.setWindowLayoutFullScreen(false).catch(() => {});
    } catch (_err) {
      // Safe fallback on hosts without synchronous window handle
    }

    const palette: LuxColorPalette = this.lastAppearance === 'light'
      ? LUX_LIGHT_PALETTE
      : LUX_DARK_PALETTE;
    syncLuxHarmonyWindowChrome(this.context, this.lastAppearance, palette);

    windowStage.loadContent('pages/Index', () => {});
  }
}
