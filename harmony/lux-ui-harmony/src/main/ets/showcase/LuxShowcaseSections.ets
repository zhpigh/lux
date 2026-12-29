/**
 * LuxShowcaseSections.ets — Settings Router & Native Slots Gallery for LuxShowcasePage.
 *
 * Keeps each ArkTS source file cleanly modular and strictly <= 400 lines.
 *
 * License: MIT OR Apache-2.0
 */

import { AboutSettingsPage } from '../settings/AboutSettingsPage';
import { AdvancedSettingsPage } from '../settings/AdvancedSettingsPage';
import { AiModelsSettingsPage } from '../settings/AiModelsSettingsPage';
import { GeneralSettingsPage } from '../settings/GeneralSettingsPage';
import { LuxSettingsTabId } from '../settings/LuxSettingsTypes';
import { McpCliSettingsPage } from '../settings/McpCliSettingsPage';
import { OpLogSettingsPage } from '../settings/OpLogSettingsPage';
import { PermissionsSettingsPage } from '../settings/PermissionsSettingsPage';
import { HardwareVideoSlot } from '../slots/HardwareVideoSlot';
import { LiveViewControlSlot } from '../slots/LiveViewControlSlot';
import { PcKeyboardShortcutSlot } from '../slots/PcKeyboardShortcutSlot';
import { ScanKitSlot } from '../slots/ScanKitSlot';
import { SparklineTelemetrySlot } from '../slots/SparklineTelemetrySlot';
import { TriLayerAiAuraSlot } from '../slots/TriLayerAiAuraSlot';
import { LuxContrastMode, LuxThemeMode } from '../tokens/LuxTheme';
import { LUX_DARK_PALETTE, LuxColorPalette, LuxMetrics } from '../tokens/LuxTokens';

@Component
export struct LuxShowcaseSettingsHost {
  @Prop activeSettingsId: LuxSettingsTabId = 'general';
  @Prop themeMode: LuxThemeMode = 'dark';
  @Prop contrastMode: LuxContrastMode = 'standard';
  @Prop reducedMotion: boolean = false;
  @Prop languageId: string = 'zh-CN';
  @Prop launchAtLogin: boolean = true;
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;

  onChangeThemeMode?: (mode: LuxThemeMode) => void;
  onChangeContrastMode?: (mode: LuxContrastMode) => void;
  onChangeReducedMotion?: (enabled: boolean) => void;
  onChangeLanguage?: (langId: string) => void;
  onChangeLaunchAtLogin?: (enabled: boolean) => void;
  onNotify?: (message: string) => void;

  build() {
    Column() {
      if (this.activeSettingsId === 'general') {
        GeneralSettingsPage({
          themeMode: this.themeMode,
          contrastMode: this.contrastMode,
          reducedMotion: this.reducedMotion,
          languageId: this.languageId,
          launchAtLogin: this.launchAtLogin,
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          onChangeThemeMode: this.onChangeThemeMode,
          onChangeContrastMode: this.onChangeContrastMode,
          onChangeReducedMotion: this.onChangeReducedMotion,
          onChangeLanguage: this.onChangeLanguage,
          onChangeLaunchAtLogin: this.onChangeLaunchAtLogin
        })
      } else if (this.activeSettingsId === 'aiModels') {
        AiModelsSettingsPage({
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          reducedMotion: this.reducedMotion
        })
      } else if (this.activeSettingsId === 'mcpCli') {
        McpCliSettingsPage({
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          reducedMotion: this.reducedMotion
        })
      } else if (this.activeSettingsId === 'permissions') {
        PermissionsSettingsPage({
          palette: this.palette,
          hairlineWidth: this.hairlineWidth
        })
      } else if (this.activeSettingsId === 'opLog') {
        OpLogSettingsPage({
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          onExportSanitized: () => {
            if (this.onNotify) {
              this.onNotify('已生成脱敏操作日志');
            }
          }
        })
      } else if (this.activeSettingsId === 'advanced') {
        AdvancedSettingsPage({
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
              this.onNotify('已恢复默认设置');
            }
          }
        })
      } else {
        AboutSettingsPage({
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          reducedMotion: this.reducedMotion,
          onSubmitFeedback: (_kind: string, _msg: string) => {
            if (this.onNotify) {
              this.onNotify('感谢反馈，已发送');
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
          palette: this.palette,
          reducedMotion: this.reducedMotion,
          onTakeoverNow: () => {
            this.notify('已 0ms 交还人类控制权');
          }
        })

        SparklineTelemetrySlot({
          palette: this.palette,
          hairlineWidth: this.hairlineWidth
        })

        ScanKitSlot({
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          onInvokeScanKit: () => {
            this.notify('正在唤起 @kit.ScanKit 原生扫码');
          }
        })

        PcKeyboardShortcutSlot({
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          onTriggerShortcut: (id: string) => {
            this.notify(`物理快捷键触发：${id}`);
          }
        })

        Column() {
          TriLayerAiAuraSlot({
            aiActive: this.aiAuraActive,
            palette: this.palette,
            hairlineWidth: this.hairlineWidth,
            onHumanTakeover: () => {
              this.aiAuraActive = false;
              this.notify('AI 光晕已归静（0% 待机 CPU）');
            }
          })
        }
        .width('100%')
        .height(LuxMetrics.liveIslandApprovalHeight)

        Column() {
          HardwareVideoSlot({
            palette: this.palette,
            hairlineWidth: this.hairlineWidth
          })
        }
        .width('100%')
        .height(LuxMetrics.sidebarMaxWidth)
      }
      .width('100%')
      .constraintSize({ maxWidth: LuxMetrics.contentMaxWidth })
      .padding(LuxMetrics.space6)
    }
    .align(Alignment.TopStart)
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }
}
