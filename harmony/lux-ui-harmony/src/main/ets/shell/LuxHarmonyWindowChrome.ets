/**
 * LuxHarmonyWindowChrome.ets — PC 2in1 Window Chrome, ColorMode Sync & Pointer Cursor Helper.
 *
 * Provides:
 * - syncLuxHarmonyWindowChrome(): synchronizes ApplicationContext.setColorMode(DARK/LIGHT),
 *   system bar colors, and hides duplicate native PC 2in1 decor (setWindowDecorVisible(false)).
 * - LuxPointerCursorHelper: safe wrapper around @ohos.multimodalInput.pointer
 *   (PointerStyle.WEST_EAST / PointerStyle.DEFAULT) for PC 2in1 split/sidebar resizers.
 * - LuxPcTitlebar: single integrated draggable PC 2in1 titlebar (window.startMoving()),
 *   Ctrl+K search trigger, and native minimize / maximize-recover / close controls (RTL-aware).
 *
 * License: MIT OR Apache-2.0
 */

import common from '@ohos.app.ability.common';
import ConfigurationConstant from '@ohos.app.ability.ConfigurationConstant';
import pointer from '@ohos.multimodalInput.pointer';
import window from '@ohos.window';
import { LuxKeycap } from '../components/LuxBadge';
import { LuxButton } from '../components/LuxButton';
import { LuxIcon } from '../components/LuxIcon';
import { luxUiText } from '../tokens/LuxHarmonyI18n';
import { isLuxLocaleRtl, LUX_LOCALE_CODE_KEY, luxStr } from '../tokens/LuxLocale';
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
      }).catch(() => {});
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
  palette: LuxColorPalette,
  hideSystemDecor: boolean = false
): void {
  try {
    const colorMode: ConfigurationConstant.ColorMode = appearance === 'dark'
      ? ConfigurationConstant.ColorMode.COLOR_MODE_DARK
      : ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT;
    ctx.getApplicationContext().setColorMode(colorMode);
  } catch (_err) {
    // Safe fallback if application context is unavailable in previewer
  }

  try {
    window.getLastWindow(ctx).then((win: window.Window) => {
      if (hideSystemDecor) {
        try {
          win.setWindowDecorVisible(false);
        } catch (_decorErr) {
          // Only supported on 2in1 / freeform windows; safe no-op on Phone/Tablet
        }
      }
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

export function minimizeLuxWindow(ctx: common.Context): void {
  try {
    window.getLastWindow(ctx).then((win: window.Window) => {
      win.minimize().catch(() => {});
    }).catch(() => {});
  } catch (_err) {
    // Safe no-op on non-PC devices
  }
}

export function toggleMaximizeLuxWindow(ctx: common.Context, currentlyMaximized: boolean): boolean {
  const nextMaximized: boolean = !currentlyMaximized;
  try {
    window.getLastWindow(ctx).then((win: window.Window) => {
      if (nextMaximized) {
        win.maximize().catch(() => {});
      } else {
        win.recover().catch(() => {});
      }
    }).catch(() => {});
  } catch (_err) {
    // Safe no-op on non-PC devices
  }
  return nextMaximized;
}

export function closeLuxWindow(ctx: common.Context): void {
  try {
    window.getLastWindow(ctx).then((win: window.Window) => {
      win.destroyWindow().catch(() => {});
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
  @State private windowMaximized: boolean = false;

  private activeLocale(): string {
    return this.locale.length > 0 ? this.locale : this.appLocale;
  }

  private isRtl(): boolean {
    return isLuxLocaleRtl(this.activeLocale());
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
        .direction(this.isRtl() ? Direction.Rtl : Direction.Ltr)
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

      // Native PC 2in1 window caption controls (trailing end: right in LTR, left in RTL)
      Row({ space: LuxMetrics.space1 }) {
        LuxButton({
          icon: 'minus',
          iconOnly: true,
          variant: 'ghost',
          buttonSize: 'xs',
          palette: this.palette,
          onAction: () => {
            minimizeLuxWindow(getContext(this));
          }
        })
        LuxButton({
          icon: this.windowMaximized ? 'collapse' : 'expand',
          iconOnly: true,
          variant: 'ghost',
          buttonSize: 'xs',
          palette: this.palette,
          onAction: () => {
            this.windowMaximized = toggleMaximizeLuxWindow(getContext(this), this.windowMaximized);
          }
        })
        LuxButton({
          icon: 'close',
          iconOnly: true,
          variant: 'ghost',
          buttonSize: 'xs',
          palette: this.palette,
          onAction: () => {
            closeLuxWindow(getContext(this));
          }
        })
      }
      .direction(this.isRtl() ? Direction.Rtl : Direction.Ltr)
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .direction(this.isRtl() ? Direction.Rtl : Direction.Ltr)
    .height(LuxFormFactorMetrics.pcTitlebarHeight)
    .padding({ left: LuxMetrics.space4, right: LuxMetrics.space3 })
    .backgroundColor(this.palette.bgSidebar)
    .opacity(LuxHarmonyOptics.solidAlpha)
    .border({
      width: { bottom: this.hairlineWidth },
      color: this.palette.border
    })
    .gesture(
      GestureGroup(
        GestureMode.Exclusive,
        TapGesture({ count: 2 }).onAction(() => {
          this.windowMaximized = toggleMaximizeLuxWindow(getContext(this), this.windowMaximized);
        }),
        PanGesture({ direction: PanDirection.All })
          .onActionStart(() => {
            startLuxWindowDrag(getContext(this));
          })
      )
    )
  }
}
