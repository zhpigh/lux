/**
 * LuxToast.ets — Fit-Content Monochrome Capsule Toast (Zero App Logo).
 *
 * Strictly adheres to components-and-overlays.md:
 * - Fit-content width (max 420vp), never stretched to full container width.
 * - Zero app logo inside Toast.
 * - 100% solid opaque elevated background (#222224 Dark / #FFFFFF Light).
 *
 * License: MIT OR Apache-2.0
 */

import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxHarmonyOptics,
  LuxMetrics,
  LuxTypography,
  LuxZIndex
} from '../tokens/LuxTokens';
import { LuxButton } from './LuxButton';
import { LuxStatusDot, LuxStatusTone } from './LuxStatusDot';

@Component
export struct LuxToast {
  @Prop visible: boolean = false;
  @Prop message: string = '';
  @Prop tone: LuxStatusTone = 'muted';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @Prop actionLabel: string = '';
  onAction?: () => void;
  onDismiss?: () => void;

  build() {
    if (this.visible && this.message.length > 0) {
      Row() {
        Row({ space: LuxMetrics.space2 }) {
          if (this.tone !== 'muted' && this.tone !== 'idle') {
            LuxStatusDot({
              tone: this.tone,
              palette: this.palette
            })
          }

          Text(this.message)
            .fontSize(LuxTypography.navItemSize)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textPrimary)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          if (this.actionLabel.length > 0) {
            LuxButton({
              label: this.actionLabel,
              variant: 'ghost',
              buttonSize: 'xs',
              palette: this.palette,
              onAction: () => {
                if (this.onAction) {
                  this.onAction();
                }
              }
            })
          }

          if (this.tone === 'danger' && this.onDismiss) {
            LuxButton({
              icon: 'close',
              iconOnly: true,
              variant: 'ghost',
              buttonSize: 'xs',
              palette: this.palette,
              onAction: () => {
                if (this.onDismiss) {
                  this.onDismiss();
                }
              }
            })
          }
        }
        .constraintSize({ maxWidth: LuxMetrics.toastMaxWidth })
        .padding({
          top: LuxMetrics.space2,
          bottom: LuxMetrics.space2,
          left: LuxMetrics.space4,
          right: LuxMetrics.space4
        })
        .backgroundColor(this.palette.bgElevated)
        .opacity(LuxHarmonyOptics.solidAlpha)
        .borderRadius(LuxMetrics.radiusCapsule)
        .border({
          width: this.hairlineWidth,
          color: this.palette.borderStrong,
          radius: LuxMetrics.radiusCapsule
        })
        .shadow({
          radius: LuxMetrics.space5,
          color: this.palette.overlayShadow,
          offsetX: LuxMetrics.space0,
          offsetY: LuxMetrics.space2
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .hitTestBehavior(HitTestMode.Transparent)
      .zIndex(LuxZIndex.toast)
    }
  }
}
