/**
 * PcKeyboardShortcutSlot.ets — HarmonyOS PC 2in1 Physical Keyboard Delegate Slot (ori / jvs).
 *
 * Bridges HarmonyOS ArkUI onKeyEvent / keyboardDelegate for PC 2in1 hardware keyboards
 * (Ctrl+K command search, Ctrl+, settings, Esc dismiss) with monochrome keycap badges.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxCard } from '../components/LuxCard';
import { LuxIcon } from '../components/LuxIcon';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxIconMetrics,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';
import { LuxShortcutBinding } from './LuxSlotTypes';

export const DEFAULT_PC_SHORTCUTS: LuxShortcutBinding[] = [
  { id: 'cmd_palette', keycap: 'Ctrl + K', label: '快速搜索与跳转', keyCode: 2027, requiresCtrlOrMeta: true },
  { id: 'open_settings', keycap: 'Ctrl + ,', label: '打开应用设置', keyCode: 2067, requiresCtrlOrMeta: true },
  { id: 'quick_voice', keycap: 'Alt + Space', label: '呼出无框语音浮条', keyCode: 2050, requiresCtrlOrMeta: false },
  { id: 'dismiss', keycap: 'Esc', label: '关闭当前浮层', keyCode: 2070, requiresCtrlOrMeta: false }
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
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  onTriggerShortcut?: (shortcutId: string) => void;

  @State private lastTriggered: string = '';

  private dispatchShortcut(id: string): void {
    this.lastTriggered = id;
    if (this.onTriggerShortcut) {
      this.onTriggerShortcut(id);
    }
  }

  build() {
    // Single root container: ArkUI requires exactly one root node per build().
    // The root Column owns the PC 2in1 keyboard focus + key event wiring.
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
            Text('PC 2in1 物理快捷键槽位')
              .fontSize(LuxTypography.sectionTitleSize)
              .fontWeight(FontWeight.Medium)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textPrimary)
              .layoutWeight(1)
            if (this.lastTriggered.length > 0) {
              Text(`最近触发：${this.lastTriggered}`)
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
                  Text(item.label)
                    .fontSize(LuxTypography.navItemSize)
                    .fontFamily(LuxTypography.fontFamilySans)
                    .fontColor(this.palette.textPrimary)
                    .layoutWeight(1)

                  // Monochrome keycap badge (radiusBtnXs 6vp, hairline border)
                  Text(item.keycap)
                    .fontSize(LuxTypography.microSize)
                    .fontFamily(LuxTypography.fontFamilyMono)
                    .fontColor(this.palette.textSecondary)
                    .padding({
                      top: LuxMetrics.space1,
                      bottom: LuxMetrics.space1,
                      left: LuxMetrics.space2,
                      right: LuxMetrics.space2
                    })
                    .backgroundColor(this.palette.bgCard2)
                    .borderRadius(LuxMetrics.radiusBtnXs)
                    .border({
                      width: this.hairlineWidth,
                      color: this.palette.border,
                      radius: LuxMetrics.radiusBtnXs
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
