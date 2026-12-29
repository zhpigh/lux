/**
 * LuxShowcaseSections.ets — Settings Router, Capture Param Helper & Slots Gallery.
 *
 * Bridges deterministic 3-HVD capture launch parameters (AppStorage / Want params)
 * and renders all 7 universal settings pages + Phone Inset Grouped Settings Root +
 * 6 HarmonyOS native capability slots with zero hardcoded CJK.
 *
 * License: MIT OR Apache-2.0
 */

import { AboutSettingsPage } from '../settings/AboutSettingsPage';
import { AdvancedSettingsPage } from '../settings/AdvancedSettingsPage';
import { AiModelsSettingsPage } from '../settings/AiModelsSettingsPage';
import { GeneralSettingsPage } from '../settings/GeneralSettingsPage';
import { LuxPhoneSettingsListPage } from '../settings/LuxPhoneSettingsListPage';
import { LuxSettingsTabId } from '../settings/LuxSettingsTypes';
import { McpCliSettingsPage } from '../settings/McpCliSettingsPage';
import { OpLogSettingsPage } from '../settings/OpLogSettingsPage';
import { PermissionsSettingsPage } from '../settings/PermissionsSettingsPage';
import { LuxFormFactor } from '../shell/LuxShellTypes';
import { HardwareVideoSlot } from '../slots/HardwareVideoSlot';
import { LiveViewControlSlot } from '../slots/LiveViewControlSlot';
import { PcKeyboardShortcutSlot } from '../slots/PcKeyboardShortcutSlot';
import { ScanKitSlot } from '../slots/ScanKitSlot';
import { SparklineTelemetrySlot } from '../slots/SparklineTelemetrySlot';
import { TriLayerAiAuraSlot } from '../slots/TriLayerAiAuraSlot';
import { luxStr } from '../tokens/LuxLocale';
import { LuxContrastMode, LuxThemeMode } from '../tokens/LuxTheme';
import { LUX_DARK_PALETTE, LuxColorPalette, LuxMetrics } from '../tokens/LuxTokens';
import { LuxCaptureState } from './LuxShowcaseGallery';

export const LUX_CAPTURE_FORM_FACTOR_KEY: string = 'lux.capture.formFactor';
export const LUX_CAPTURE_STATE_KEY: string = 'lux.capture.state';
export const LUX_CAPTURE_SETTINGS_TAB_KEY: string = 'lux.capture.settingsTab';
export const LUX_CAPTURE_PHONE_DETAIL_KEY: string = 'lux.capture.phoneSettingsDetail';

export interface LuxCaptureLaunchConfig {
  readonly formFactor?: LuxFormFactor;
  readonly captureState?: LuxCaptureState;
  readonly settingsTab?: LuxSettingsTabId;
  readonly phoneSettingsDetail?: boolean;
}

export function applyLuxCaptureLaunchConfig(config: LuxCaptureLaunchConfig): void {
  if (config.formFactor !== undefined) {
    AppStorage.setOrCreate<string>(LUX_CAPTURE_FORM_FACTOR_KEY, config.formFactor);
  }
  if (config.captureState !== undefined) {
    AppStorage.setOrCreate<string>(LUX_CAPTURE_STATE_KEY, config.captureState);
  }
  if (config.settingsTab !== undefined) {
    AppStorage.setOrCreate<string>(LUX_CAPTURE_SETTINGS_TAB_KEY, config.settingsTab);
  }
  if (config.phoneSettingsDetail !== undefined) {
    AppStorage.setOrCreate<boolean>(LUX_CAPTURE_PHONE_DETAIL_KEY, config.phoneSettingsDetail);
  }
}

export function applyLuxCaptureWantParameters(params: Record<string, Object> | undefined): void {
  if (params === undefined) {
    return;
  }
  const ff: Object | undefined = params['luxFormFactor'];
  if (typeof ff === 'string') {
    AppStorage.setOrCreate<string>(LUX_CAPTURE_FORM_FACTOR_KEY, ff);
  }
  const st: Object | undefined = params['luxState'];
  if (typeof st === 'string') {
    AppStorage.setOrCreate<string>(LUX_CAPTURE_STATE_KEY, st);
  }
  const tab: Object | undefined = params['luxSettingsTab'];
  if (typeof tab === 'string') {
    AppStorage.setOrCreate<string>(LUX_CAPTURE_SETTINGS_TAB_KEY, tab);
  }
  const detail: Object | undefined = params['luxPhoneSettingsDetail'];
  if (typeof detail === 'boolean') {
    AppStorage.setOrCreate<boolean>(LUX_CAPTURE_PHONE_DETAIL_KEY, detail);
  }
}

@Component
export struct LuxShowcaseSettingsHost {
  @Prop activeSettingsId: LuxSettingsTabId = 'general';
  @Prop themeMode: LuxThemeMode = 'dark';
  @Prop contrastMode: LuxContrastMode = 'standard';
  @Prop reducedMotion: boolean = false;
  @Prop languageId: string = 'zh-Hans';
  @Prop launchAtLogin: boolean = true;
  @Prop silentLaunchToTray: boolean = true;
  @Prop isPhone: boolean = false;
  @Prop phoneShowingDetail: boolean = false;
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;

  onChangeThemeMode?: (mode: LuxThemeMode) => void;
  onChangeContrastMode?: (mode: LuxContrastMode) => void;
  onChangeReducedMotion?: (enabled: boolean) => void;
  onChangeLanguage?: (langId: string) => void;
  onChangeLaunchAtLogin?: (enabled: boolean) => void;
  onChangeSilentLaunch?: (enabled: boolean) => void;
  onSelectPhoneTab?: (tabId: LuxSettingsTabId) => void;
  onCloseSettings?: () => void;
  onOpenFeedback?: () => void;
  onNotify?: (message: string) => void;

  build() {
    Column() {
      if (this.isPhone && !this.phoneShowingDetail) {
        LuxPhoneSettingsListPage({
          locale: this.languageId,
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          onBack: this.onCloseSettings,
          onSelectTab: this.onSelectPhoneTab,
          onOpenFeedback: this.onOpenFeedback
        })
      } else if (this.activeSettingsId === 'general') {
        GeneralSettingsPage({
          themeMode: this.themeMode,
          contrastMode: this.contrastMode,
          reducedMotion: this.reducedMotion,
          languageId: this.languageId,
          launchAtLogin: this.launchAtLogin,
          silentLaunchToTray: this.silentLaunchToTray,
          isPhone: this.isPhone,
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          onChangeThemeMode: this.onChangeThemeMode,
          onChangeContrastMode: this.onChangeContrastMode,
          onChangeReducedMotion: this.onChangeReducedMotion,
          onChangeLanguage: this.onChangeLanguage,
          onChangeLaunchAtLogin: this.onChangeLaunchAtLogin,
          onChangeSilentLaunch: this.onChangeSilentLaunch
        })
      } else if (this.activeSettingsId === 'aiModels') {
        AiModelsSettingsPage({
          locale: this.languageId,
          isPhone: this.isPhone,
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          reducedMotion: this.reducedMotion
        })
      } else if (this.activeSettingsId === 'mcpCli') {
        McpCliSettingsPage({
          locale: this.languageId,
          isPhone: this.isPhone,
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          reducedMotion: this.reducedMotion
        })
      } else if (this.activeSettingsId === 'permissions') {
        PermissionsSettingsPage({
          locale: this.languageId,
          isPhone: this.isPhone,
          palette: this.palette,
          hairlineWidth: this.hairlineWidth
        })
      } else if (this.activeSettingsId === 'opLog') {
        OpLogSettingsPage({
          locale: this.languageId,
          isPhone: this.isPhone,
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          onExportSanitized: () => {
            if (this.onNotify) {
              this.onNotify(luxStr(this.languageId, 'opLogExport'));
            }
          }
        })
      } else if (this.activeSettingsId === 'advanced') {
        AdvancedSettingsPage({
          locale: this.languageId,
          isPhone: this.isPhone,
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          onResetDefaults: () => {
            if (this.onChangeThemeMode) {
              this.onChangeThemeMode('system');
            }
            if (this.onChangeContrastMode) {
              this.onChangeContrastMode('standard');
            }
            if (this.onNotify) {
              this.onNotify(luxStr(this.languageId, 'advResetDefaults'));
            }
          }
        })
      } else {
        AboutSettingsPage({
          locale: this.languageId,
          isPhone: this.isPhone,
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          reducedMotion: this.reducedMotion,
          onSubmitFeedback: (_kind: string, _msg: string) => {
            if (this.onNotify) {
              this.onNotify(luxStr(this.languageId, 'done'));
            }
          }
        })
      }
    }
    .width('100%')
    .height('100%')
  }
}

@Component
export struct LuxShowcaseSlotsGallery {
  @Prop locale: string = 'zh-Hans';
  @Prop isPhone: boolean = false;
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @Prop reducedMotion: boolean = false;
  onNotify?: (message: string) => void;

  @State private aiAuraActive: boolean = true;

  private notify(msg: string): void {
    if (this.onNotify) {
      this.onNotify(msg);
    }
  }

  build() {
    Scroll() {
      Column({ space: LuxMetrics.space4 }) {
        LiveViewControlSlot({
          mode: 'expanded_controlling',
          locale: this.locale,
          palette: this.palette,
          reducedMotion: this.reducedMotion,
          onTakeoverNow: () => {
            this.notify(luxStr(this.locale, 'wristTakeover'));
          }
        })

        SparklineTelemetrySlot({
          locale: this.locale,
          palette: this.palette,
          hairlineWidth: this.hairlineWidth
        })

        ScanKitSlot({
          locale: this.locale,
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          onInvokeScanKit: () => {
            this.notify('ScanKit');
          }
        })

        PcKeyboardShortcutSlot({
          locale: this.locale,
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          onTriggerShortcut: (id: string) => {
            this.notify(id);
          }
        })

        Column() {
          TriLayerAiAuraSlot({
            aiActive: this.aiAuraActive,
            locale: this.locale,
            palette: this.palette,
            hairlineWidth: this.hairlineWidth,
            onHumanTakeover: () => {
              this.aiAuraActive = false;
              this.notify(luxStr(this.locale, 'done'));
            }
          })
        }
        .width('100%')
        .height(LuxMetrics.liveIslandApprovalHeight)

        Column() {
          HardwareVideoSlot({
            locale: this.locale,
            palette: this.palette,
            hairlineWidth: this.hairlineWidth
          })
        }
        .width('100%')
        .height(LuxMetrics.sidebarMaxWidth)
      }
      .width('100%')
      .constraintSize({ maxWidth: LuxMetrics.contentMaxWidth })
      .padding(this.isPhone ? LuxMetrics.space4 : LuxMetrics.space6)
    }
    .align(Alignment.TopStart)
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }
}
