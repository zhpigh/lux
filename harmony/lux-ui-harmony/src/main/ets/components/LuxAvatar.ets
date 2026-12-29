/**
 * LuxAvatar.ets — Monochrome Initials / Icon Avatar with Status Dot Cutout.
 *
 * Strictly neutral surface ramp with optional jewel presence dot cutout.
 *
 * License: MIT OR Apache-2.0
 */

import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';
import { LuxIcon, LuxIconName } from './LuxIcon';
import { LuxStatusDot, LuxStatusTone } from './LuxStatusDot';

@Component
export struct LuxAvatar {
  @Prop initials: string = '';
  @Prop icon?: LuxIconName = undefined;
  @Prop avatarSize: number = LuxMetrics.navItemHeight;
  @Prop statusTone?: LuxStatusTone = undefined;
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;

  private normalizedInitials(): string {
    const clean: string = this.initials.trim();
    if (clean.length <= 2) {
      return clean.toUpperCase();
    }
    return clean.substring(0, 2).toUpperCase();
  }

  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Row() {
        if (this.icon !== undefined) {
          LuxIcon({
            name: this.icon,
            iconSize: this.avatarSize * 0.5,
            iconColor: this.palette.textPrimary
          })
        } else {
          Text(this.normalizedInitials())
            .fontSize(Math.max(LuxTypography.microSize, this.avatarSize * 0.36))
            .fontWeight(FontWeight.Medium)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textPrimary)
            .maxLines(1)
        }
      }
      .width(this.avatarSize)
      .height(this.avatarSize)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .backgroundColor(this.palette.bgCard2)
      .borderRadius(LuxMetrics.radiusCapsule)
      .border({
        width: this.hairlineWidth,
        color: this.palette.border,
        radius: LuxMetrics.radiusCapsule
      })

      if (this.statusTone !== undefined) {
        LuxStatusDot({
          tone: this.statusTone,
          palette: this.palette,
          large: true,
          cutoutColor: this.palette.bgCard
        })
      }
    }
    .width(this.avatarSize)
    .height(this.avatarSize)
  }
}
