/**
 * PcKeyboardShortcutSlot.ets — HarmonyOS PC 2in1 Physical Keyboard Delegate Slot (ori / jvs).
 *
 * Bridges ArkUI onKeyEvent for PC 2in1 hardware keyboards (Ctrl+K, Ctrl+,, Esc)
 * using monochrome LuxKeycap badges and 30-locale labels.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxKeycap } from '../components/LuxBadge';
import { LuxCard } from '../components/LuxCard';
import { LuxIcon } from '../components/LuxIcon';
import { luxUiText } from '../tokens/LuxHarmonyI18n';
import { LUX_LOCALE_CODE_KEY } from '../tokens/LuxLocale';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxIconMetrics,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';
import { LuxShortcutBinding } from './LuxSlotTypes';

export const DEFAULT_PC_SHORTCUTS: LuxShortcutBinding[] = [
  { id: 'cmd_palette', keycap: 'Ctrl + K', label: 'shortcutCmdPalette', keyCode: 2027, requiresCtrlOrMeta: true },
  { id: 'open_settings', keycap: 'Ctrl + ,', label: 'shortcutOpenSettings', keyCode: 2067, requiresCtrlOrMeta: true },
  { id: 'quick_voice', keycap: 'Alt + Space', label: 'shortcutVoiceBar', keyCode: 2050, requiresCtrlOrMeta: false },
  { id: 'dismiss', keycap: 'Esc', label: 'shortcutDismiss', keyCode: 2070, requiresCtrlOrMeta: false }
];

export class LuxKeyboardDelegate {
  private bindings: LuxShortcutBinding[];
  private onDispatch: (shortcutId: string) => void;

  constructor(
    bindings: LuxShortcutBinding[],
    onDispatch: (shortcutId: string) => void
  ) {
    this.bindings = bindings;
    this.onDispatch = onDispatch;
  }

  public handleKeyEvent(event: KeyEvent): boolean {
    if (event.type !== KeyType.Down) {
      return false;
    }
    for (let i = 0; i < this.bindings.length; i++) {
      const binding: LuxShortcutBinding = this.bindings[i];
      if (event.keyCode === binding.keyCode) {
        this.onDispatch(binding.id);
        return true;
      }
    }
    return false;
  }
}

@Component
export struct PcKeyboardShortcutSlot {
  @Prop bindings: LuxShortcutBinding[] = DEFAULT_PC_SHORTCUTS;
  @Prop locale: string = 'zh-Hans';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @StorageProp(LUX_LOCALE_CODE_KEY) private appLocale: string = 'zh-Hans';
  onTriggerShortcut?: (shortcutId: string) => void;

  @State private lastTriggered: string = '';

  private activeLocale(): string {
    return this.locale.length > 0 ? this.locale : this.appLocale;
  }

  private dispatchShortcut(id: string): void {
    this.lastTriggered = id;
    if (this.onTriggerShortcut) {
      this.onTriggerShortcut(id);
    }
  }

  build() {
    Column() {
      LuxCard({
        palette: this.palette,
        hairlineWidth: this.hairlineWidth,
        cardPadding: LuxMetrics.space4
      }) {
        Column({ space: LuxMetrics.space3 }) {
          Row({ space: LuxMetrics.space2 }) {
            LuxIcon({
              name: 'keyboard',
              iconSize: LuxIconMetrics.navIconSize,
              iconColor: this.palette.textPrimary
            })
            Text(luxUiText(this.activeLocale(), 'pcShortcutsTitle'))
              .fontSize(LuxTypography.sectionTitleSize)
              .fontWeight(FontWeight.Medium)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textPrimary)
              .layoutWeight(1)
            if (this.lastTriggered.length > 0) {
              Text(`${luxUiText(this.activeLocale(), 'lastTriggered')}: ${this.lastTriggered}`)
                .fontSize(LuxTypography.microSize)
                .fontFamily(LuxTypography.fontFamilyMono)
                .fontColor(this.palette.textMuted)
            }
          }
          .width('100%')

          Column({ space: LuxMetrics.space2 }) {
            ForEach(
              this.bindings,
              (item: LuxShortcutBinding) => {
                Row({ space: LuxMetrics.space3 }) {
                  Text(luxUiText(this.activeLocale(), item.label))
                    .fontSize(LuxTypography.navItemSize)
                    .fontFamily(LuxTypography.fontFamilySans)
                    .fontColor(this.palette.textPrimary)
                    .layoutWeight(1)

                  LuxKeycap({
                    label: item.keycap,
                    palette: this.palette,
                    hairlineWidth: this.hairlineWidth
                  })
                }
                .width('100%')
                .height(LuxMetrics.btnMdHeight)
                .padding({ left: LuxMetrics.space2, right: LuxMetrics.space2 })
                .borderRadius(LuxMetrics.radiusControl)
                .backgroundColor(
                  this.lastTriggered === item.id
                    ? this.palette.navActive
                    : this.palette.transparent
                )
                .onClick(() => {
                  this.dispatchShortcut(item.id);
                })
              },
              (item: LuxShortcutBinding) => item.id
            )
          }
          .width('100%')
        }
        .width('100%')
      }
    }
    .width('100%')
    .focusable(true)
    .onKeyEvent((event: KeyEvent) => {
      const delegate = new LuxKeyboardDelegate(this.bindings, (id: string) => {
        this.dispatchShortcut(id);
      });
      delegate.handleKeyEvent(event);
    })
  }
}
