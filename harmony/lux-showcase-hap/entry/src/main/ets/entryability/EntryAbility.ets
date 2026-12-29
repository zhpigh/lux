/**
 * EntryAbility.ets — Stage Model UIAbility Host for @lux-ui/harmony 3-HVD Capture.
 *
 * Forwards Want parameters in both onCreate and onNewWant to AppStorage via
 * applyLuxCaptureWantParameters() so `hdc aa start` switches formFactor and
 * captureState instantaneously on live singleton instances without restarting.
 * Also syncs ApplicationContext colorMode and hides duplicate PC 2in1 decor.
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
  private isPcFormFactor: boolean = false;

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

  private resolvePcModeFromWant(want: Want): boolean {
    const params: Record<string, Object> | undefined = want.parameters;
    if (params !== undefined) {
      const ff: Object | undefined = params['luxFormFactor'];
      if (typeof ff === 'string') {
        return ff === 'pc2in1';
      }
    }
    return this.isPcFormFactor;
  }

  private applyWantAndSyncChrome(want: Want): void {
    applyLuxCaptureWantParameters(want.parameters);
    this.lastAppearance = this.resolveAppearanceFromWant(want);
    this.isPcFormFactor = this.resolvePcModeFromWant(want);
    const palette: LuxColorPalette = this.lastAppearance === 'light'
      ? LUX_LIGHT_PALETTE
      : LUX_DARK_PALETTE;
    syncLuxHarmonyWindowChrome(this.context, this.lastAppearance, palette, this.isPcFormFactor);
  }

  onCreate(want: Want, _launchParam: AbilityConstant.LaunchParam): void {
    applyLuxCaptureWantParameters(want.parameters);
    this.lastAppearance = this.resolveAppearanceFromWant(want);
    this.isPcFormFactor = this.resolvePcModeFromWant(want);
  }

  onNewWant(want: Want, _launchParam: AbilityConstant.LaunchParam): void {
    this.applyWantAndSyncChrome(want);
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    try {
      const mainWindow: window.Window = windowStage.getMainWindowSync();
      mainWindow.setWindowLayoutFullScreen(false).catch(() => {});
      if (this.isPcFormFactor) {
        try {
          mainWindow.setWindowDecorVisible(false);
        } catch (_decorErr) {
          // Only supported on 2in1 / freeform windows
        }
      }
    } catch (_err) {
      // Safe fallback on hosts without synchronous window handle
    }

    const palette: LuxColorPalette = this.lastAppearance === 'light'
      ? LUX_LIGHT_PALETTE
      : LUX_DARK_PALETTE;
    syncLuxHarmonyWindowChrome(this.context, this.lastAppearance, palette, this.isPcFormFactor);

    windowStage.loadContent('pages/Index', () => {});
  }
}
