/**
 * LuxStatusDot.ets — High-Purity Jewel Status Dot (6vp / 7vp).
 *
 * Strictly restrained jewel tones (#30D158 / #64D2FF / #FFD60A / #FF453A in dark;
 * #248A3D / #0071E3 / #B25000 / #D70015 in light) against opaque canvas.
 *
 * License: MIT OR Apache-2.0
 */

import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxMetrics
} from '../tokens/LuxTokens';

export type LuxStatusTone = 'idle' | 'muted' | 'success' | 'info' | 'warning' | 'danger';

@Component
export struct LuxStatusDot {
  @Prop tone: LuxStatusTone = 'muted';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop large: boolean = false;
  @Prop outlined: boolean = false;
  @Prop cutoutColor?: string = undefined;

  private resolveDotColor(): string {
    if (this.tone === 'success') {
      return this.palette.statusGreen;
    }
    if (this.tone === 'info') {
      return this.palette.statusBlue;
    }
    if (this.tone === 'warning') {
      return this.palette.statusYellow;
    }
    if (this.tone === 'danger') {
      return this.palette.statusRed;
    }
    return this.palette.textMuted;
  }

  build() {
    Row()
      .width(this.large ? LuxMetrics.statusDotLgSize : LuxMetrics.statusDotSize)
      .height(this.large ? LuxMetrics.statusDotLgSize : LuxMetrics.statusDotSize)
      .borderRadius(LuxMetrics.radiusCapsule)
      .backgroundColor(
        this.outlined || this.tone === 'idle'
          ? this.palette.transparent
          : this.resolveDotColor()
      )
      .border({
        width: this.outlined || this.tone === 'idle'
          ? LuxMetrics.auraRingWidth
          : (this.cutoutColor !== undefined ? LuxMetrics.auraRingWidth : LuxMetrics.borderNone),
        color: this.outlined || this.tone === 'idle'
          ? this.resolveDotColor()
          : (this.cutoutColor ?? this.palette.transparent),
        radius: LuxMetrics.radiusCapsule
      })
  }
}
