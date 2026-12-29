/**
 * LuxHarmonyWindowChrome.ets — PC 2in1 Window Chrome, Titlebar Sync & Pointer Cursor Helper.
 *
 * Provides:
 * - syncLuxHarmonyWindowChrome(): synchronizes system titlebar/status-bar dark/light
 *   colors (#333333 dark / #F6F7F9 light) via window.setWindowSystemBarProperties.
 * - LuxPointerCursorHelper: safe wrapper around @ohos.multimodalInput.pointer
 *   (PointerStyle.WEST_EAST / PointerStyle.DEFAULT) for PC 2in1 split/sidebar resizers.
 * - LuxPcTitlebar: draggable PC 2in1 titlebar strip (window.startMoving()) + Ctrl+K button.
 *
 * License: MIT OR Apache-2.0
 */

import common from '@ohos.app.ability.common';
import pointer from '@ohos.multimodalInput.pointer';
import window from '@ohos.window';
import { LuxKeycap } from '../components/LuxBadge';
import { LuxIcon } from '../components/LuxIcon';
import { luxUiText } from '../tokens/LuxHarmonyI18n';
import { LUX_LOCALE_CODE_KEY, luxStr } from '../tokens/LuxLocale';
import { LuxResolvedAppearance } from '../tokens/LuxTheme';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxFormFactorMetrics,
  LuxHarmonyOptics,
  LuxIconMetrics,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';

export class LuxPointerCursorHelper {
  private static cachedWindowId: number = -1;

  public static setHorizontalResize(ctx: common.Context, active: boolean): void {
    const style: pointer.PointerStyle = active
      ? pointer.PointerStyle.WEST_EAST
      : pointer.PointerStyle.DEFAULT;
    if (LuxPointerCursorHelper.cachedWindowId >= 0) {
      LuxPointerCursorHelper.applyStyle(LuxPointerCursorHelper.cachedWindowId, style);
      return;
    }
    try {
      window.getLastWindow(ctx).then((win: window.Window) => {
        const props: window.WindowProperties = win.getWindowProperties();
        LuxPointerCursorHelper.cachedWindowId = props.id;
        LuxPointerCursorHelper.applyStyle(props.id, style);
      }).catch(() => {
        // Safe no-op on platforms without pointer capability
      });
    } catch (_err) {
      // Safe no-op in preview/headless environments
    }
  }

  private static applyStyle(windowId: number, style: pointer.PointerStyle): void {
    try {
      pointer.setPointerStyleSync(windowId, style);
    } catch (_err) {
      try {
        pointer.setPointerStyle(windowId, style).catch(() => {});
      } catch (_inner) {
        // Ignore on touch-only devices
      }
    }
  }
}

export function syncLuxHarmonyWindowChrome(
  ctx: common.Context,
  appearance: LuxResolvedAppearance,
  palette: LuxColorPalette
): void {
  try {
    window.getLastWindow(ctx).then((win: window.Window) => {
      const barProps: window.SystemBarProperties = {
        statusBarColor: palette.windowTitlebarBg,
        navigationBarColor: palette.bgCanvas,
        statusBarContentColor: palette.textPrimary,
        navigationBarContentColor: palette.textPrimary,
        isStatusBarLightIcon: appearance === 'dark',
        isNavigationBarLightIcon: appearance === 'dark'
      };
      win.setWindowSystemBarProperties(barProps).catch(() => {});
    }).catch(() => {});
  } catch (_err) {
    // Safe no-op in previewer
  }
}

export function startLuxWindowDrag(ctx: common.Context): void {
  try {
    window.getLastWindow(ctx).then((win: window.Window) => {
      win.startMoving().catch(() => {});
    }).catch(() => {});
  } catch (_err) {
    // Safe no-op on non-PC devices
  }
}

@Component
export struct LuxPcTitlebar {
  @Prop title: string = 'jvs';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @Prop locale: string = 'zh-Hans';
  @StorageProp(LUX_LOCALE_CODE_KEY) private appLocale: string = 'zh-Hans';
  onOpenCommandPalette?: () => void;

  @State private searchHovered: boolean = false;

  private activeLocale(): string {
    return this.locale.length > 0 ? this.locale : this.appLocale;
  }

  build() {
    Row({ space: LuxMetrics.space3 }) {
      Text(this.title)
        .fontSize(LuxTypography.captionSize)
        .fontWeight(FontWeight.Medium)
        .fontFamily(LuxTypography.fontFamilySans)
        .fontColor(this.palette.textSecondary)

      Blank()

      if (this.onOpenCommandPalette) {
        Row({ space: LuxMetrics.space2 }) {
          LuxIcon({
            name: 'search',
            iconSize: LuxIconMetrics.backIconSize,
            iconColor: this.palette.textMuted
          })
          Text(luxStr(this.activeLocale(), 'search'))
            .fontSize(LuxTypography.captionSize)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textMuted)
          LuxKeycap({
            label: 'Ctrl+K',
            palette: this.palette,
            hairlineWidth: this.hairlineWidth
          })
        }
        .height(LuxMetrics.controlSmHeight)
        .padding({ left: LuxMetrics.space3, right: LuxMetrics.space2 })
        .backgroundColor(this.searchHovered ? this.palette.navHover : this.palette.bgCard)
        .borderRadius(LuxMetrics.radiusControl)
        .border({
          width: this.hairlineWidth,
          color: this.palette.border,
          radius: LuxMetrics.radiusControl
        })
        .accessibilityText(luxUiText(this.activeLocale(), 'openCmdk'))
        .onHover((hovering: boolean) => {
          this.searchHovered = hovering;
        })
        .onClick(() => {
          if (this.onOpenCommandPalette) {
            this.onOpenCommandPalette();
          }
        })
      }

      Blank()
    }
    .width('100%')
    .height(LuxFormFactorMetrics.pcTitlebarHeight)
    .padding({ left: LuxMetrics.space4, right: LuxMetrics.space4 })
    .backgroundColor(this.palette.windowTitlebarBg)
    .opacity(LuxHarmonyOptics.solidAlpha)
    .border({
      width: { bottom: this.hairlineWidth },
      color: this.palette.border
    })
    .gesture(
      PanGesture({ direction: PanDirection.All })
        .onActionStart(() => {
          startLuxWindowDrag(getContext(this));
        })
    )
  }
}
