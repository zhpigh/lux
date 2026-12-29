/**
 * LuxShell.ets — 3-Device Adaptive HarmonyOS NEXT Application Shell (v2.0 SSOT).
 *
 * Adaptive modes:
 * 1. Phone (< 600vp, harmony-phone): Large Title header + locked 22vp/52vp bottom tab bar
 *    + native Inset Grouped Settings root & push navigation.
 * 2. Foldable / Tablet (600-1119vp, harmony-tablet): Fixed 72vp icon rail + centered
 *    collapsed theme cycle button + 184vp settings sidebar.
 * 3. PC 2in1 (>= 1120vp, harmony-pc): Draggable titlebar + Ctrl+K command palette +
 *    resizable main sidebar (156/72vp) + settings sidebar (184vp, 156-260vp) with
 *    native pointer.PointerStyle.WEST_EAST cursor & RTL delta inversion.
 *
 * License: MIT OR Apache-2.0
 */

import {
  isLuxLocaleRtl,
  LUX_LOCALE_CODE_KEY,
  luxStr,
  resolveLuxDirection
} from '../tokens/LuxLocale';
import { LuxThemeMode } from '../tokens/LuxTheme';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxHarmonyOptics,
  LuxMetrics,
  LuxZIndex
} from '../tokens/LuxTokens';
import { LuxPcTitlebar, LuxPointerCursorHelper } from './LuxHarmonyWindowChrome';
import { LuxPhoneBottomBar, LuxPhoneTopBar } from './LuxShellChrome';
import { LuxMainSidebarPane, LuxSettingsSidebarPane } from './LuxShellSidebars';
import {
  clampMainSidebarWidth,
  clampSettingsSidebarWidth,
  LuxFormFactor,
  LuxNavItem,
  resolveLuxFormFactor,
  shouldAutoCollapseMainSidebar
} from './LuxShellTypes';

@Component
export struct LuxShell {
  @Prop brandName: string = 'jvs';
  @Prop navItems: LuxNavItem[] = [];
  @Prop activeNavId: string = '';
  @Prop settingsItems: LuxNavItem[] = [];
  @Prop activeSettingsId: string = '';
  @Prop inSettings: boolean = false;
  @Prop phoneSettingsShowingDetail: boolean = false;
  @Prop phoneTopTitle: string = '';
  @Prop phoneBackLabel: string = '';
  @Prop themeMode: LuxThemeMode = 'system';
  @Prop locale: string = 'zh-Hans';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @Prop reducedMotion: boolean = false;
  @Prop formFactorOverride?: LuxFormFactor = undefined;
  @Prop showPcTitlebar: boolean = true;
  @Prop hidePhoneBottomBar: boolean = false;
  @Prop keyboardOpen: boolean = false;
  @Prop bottomSafeInsetVp: number = 0;
  @StorageProp(LUX_LOCALE_CODE_KEY) private appLocale: string = 'zh-Hans';
  @BuilderParam mainContent: () => void = this.defaultContent;

  onSelectNav?: (id: string) => void;
  onSelectSettings?: (id: string) => void;
  onOpenSettings?: () => void;
  onCloseSettings?: () => void;
  onPhoneBack?: () => void;
  onOpenFeedback?: () => void;
  onOpenCommandPalette?: () => void;
  onChangeThemeMode?: (mode: LuxThemeMode) => void;

  @State private viewportWidth: number = LuxMetrics.tabletMaxWidth;
  @State private sidebarCollapsed: boolean = false;
  @State private mainSidebarWidth: number = LuxMetrics.sidebarExpandedWidth;
  @State private settingsSidebarWidth: number = LuxMetrics.settingsSidebarDefaultWidth;
  @State private dragStartWidth: number = LuxMetrics.sidebarExpandedWidth;
  @State private resizerHovered: boolean = false;
  @State private resizerDragging: boolean = false;

  @Builder
  private defaultContent() {
  }

  private activeLocale(): string {
    return this.locale.length > 0 ? this.locale : this.appLocale;
  }

  private isRtl(): boolean {
    return isLuxLocaleRtl(this.activeLocale());
  }

  private effectiveFormFactor(): LuxFormFactor {
    return this.formFactorOverride !== undefined
      ? this.formFactorOverride
      : resolveLuxFormFactor(this.viewportWidth);
  }

  private isRailMode(): boolean {
    const ff: LuxFormFactor = this.effectiveFormFactor();
    return ff === 'foldable' || ff === 'tablet';
  }

  private isCollapsedVisual(): boolean {
    return this.isRailMode() || this.sidebarCollapsed;
  }

  private currentMainSidebarWidth(): number {
    return this.isCollapsedVisual()
      ? LuxMetrics.sidebarCollapsedWidth
      : this.mainSidebarWidth;
  }

  private phoneNavItemsWithSettings(): LuxNavItem[] {
    if (this.navItems.some((n: LuxNavItem) => n.id === '__settings__')) {
      return this.navItems;
    }
    return this.navItems.concat([{
      id: '__settings__',
      label: luxStr(this.activeLocale(), 'settings'),
      icon: 'settings'
    }]);
  }

  private updateResizerCursor(active: boolean): void {
    LuxPointerCursorHelper.setHorizontalResize(getContext(this), active);
  }

  @Builder
  private renderResizer(isSettings: boolean) {
    Stack({ alignContent: Alignment.Center }) {
      Row()
        .width(this.hairlineWidth)
        .height('100%')
        .backgroundColor(this.palette.border)

      Row()
        .width(LuxMetrics.resizerHitWidth)
        .height('100%')
        .backgroundColor(
          this.resizerDragging
            ? this.palette.resizerActive
            : (this.resizerHovered ? this.palette.resizerHover : this.palette.transparent)
        )
    }
    .width(LuxMetrics.resizerHitWidth)
    .height('100%')
    .margin({ left: LuxMetrics.resizerMarginOffset, right: LuxMetrics.resizerMarginOffset })
    .zIndex(LuxZIndex.resizer)
    .onHover((hovering: boolean) => {
      this.resizerHovered = hovering;
      this.updateResizerCursor(hovering || this.resizerDragging);
    })
    .gesture(
      GestureGroup(
        GestureMode.Exclusive,
        TapGesture({ count: 2 }).onAction(() => {
          if (isSettings) {
            this.settingsSidebarWidth = LuxMetrics.settingsSidebarDefaultWidth;
          } else {
            this.sidebarCollapsed = false;
            this.mainSidebarWidth = LuxMetrics.sidebarExpandedWidth;
          }
        }),
        PanGesture({ direction: PanDirection.Horizontal })
          .onActionStart(() => {
            this.resizerDragging = true;
            this.dragStartWidth = isSettings
              ? this.settingsSidebarWidth
              : this.currentMainSidebarWidth();
            this.updateResizerCursor(true);
          })
          .onActionUpdate((event: GestureEvent) => {
            const deltaX: number = this.isRtl() ? -event.offsetX : event.offsetX;
            const nextWidth: number = this.dragStartWidth + deltaX;
            if (isSettings) {
              this.settingsSidebarWidth = clampSettingsSidebarWidth(nextWidth);
            } else if (shouldAutoCollapseMainSidebar(nextWidth)) {
              this.sidebarCollapsed = true;
            } else {
              this.sidebarCollapsed = false;
              this.mainSidebarWidth = clampMainSidebarWidth(nextWidth);
            }
          })
          .onActionEnd(() => {
            this.resizerDragging = false;
            this.updateResizerCursor(this.resizerHovered);
          })
      )
    )
  }

  @Builder
  private renderDesktopOrRailShell() {
    Column() {
      if (this.effectiveFormFactor() === 'pc2in1' && this.showPcTitlebar) {
        LuxPcTitlebar({
          title: this.brandName,
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          locale: this.activeLocale(),
          onOpenCommandPalette: this.onOpenCommandPalette
        })
      }

      Row() {
        if (this.inSettings) {
          LuxSettingsSidebarPane({
            settingsItems: this.settingsItems,
            activeSettingsId: this.activeSettingsId,
            sidebarWidth: this.settingsSidebarWidth,
            locale: this.activeLocale(),
            palette: this.palette,
            onCloseSettings: this.onCloseSettings,
            onSelectSettings: this.onSelectSettings
          })
          this.renderResizer(true)
        } else {
          LuxMainSidebarPane({
            brandName: this.brandName,
            navItems: this.navItems,
            activeNavId: this.activeNavId,
            inSettings: this.inSettings,
            isPc2in1: this.effectiveFormFactor() === 'pc2in1',
            compactRail: this.isCollapsedVisual(),
            sidebarWidth: this.currentMainSidebarWidth(),
            themeMode: this.themeMode,
            locale: this.activeLocale(),
            palette: this.palette,
            reducedMotion: this.reducedMotion,
            onToggleCollapse: () => {
              this.sidebarCollapsed = !this.sidebarCollapsed;
            },
            onSelectNav: this.onSelectNav,
            onOpenFeedback: this.onOpenFeedback,
            onOpenSettings: this.onOpenSettings,
            onChangeThemeMode: this.onChangeThemeMode
          })

          if (this.effectiveFormFactor() === 'pc2in1') {
            this.renderResizer(false)
          } else {
            Row()
              .width(this.hairlineWidth)
              .height('100%')
              .backgroundColor(this.palette.border)
          }
        }

        Column() {
          this.mainContent()
        }
        .layoutWeight(1)
        .height('100%')
        .backgroundColor(this.palette.bgCanvas)
        .opacity(LuxHarmonyOptics.solidAlpha)
      }
      .width('100%')
      .direction(resolveLuxDirection(this.activeLocale()))
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
  }

  build() {
    Column() {
      if (this.effectiveFormFactor() === 'phone') {
        Column() {
          if (!this.inSettings || this.phoneSettingsShowingDetail) {
            LuxPhoneTopBar({
              brandName: this.brandName,
              pageTitle: this.phoneTopTitle,
              showBack: this.inSettings && this.phoneSettingsShowingDetail,
              backLabel: this.phoneBackLabel.length > 0
                ? this.phoneBackLabel
                : luxStr(this.activeLocale(), 'settings'),
              locale: this.activeLocale(),
              palette: this.palette,
              hairlineWidth: this.hairlineWidth,
              reducedMotion: this.reducedMotion,
              onBack: () => {
                if (this.onPhoneBack) {
                  this.onPhoneBack();
                } else if (this.onCloseSettings) {
                  this.onCloseSettings();
                }
              }
            })
          }

          Column() {
            this.mainContent()
          }
          .layoutWeight(1)
          .width('100%')
          .backgroundColor(this.palette.bgCanvasMobileGrouped)
          .opacity(LuxHarmonyOptics.solidAlpha)

          if (!this.inSettings && !this.hidePhoneBottomBar && !this.keyboardOpen) {
            LuxPhoneBottomBar({
              navItems: this.phoneNavItemsWithSettings(),
              activeNavId: this.inSettings ? '__settings__' : this.activeNavId,
              bottomSafeInsetVp: this.bottomSafeInsetVp,
              palette: this.palette,
              hairlineWidth: this.hairlineWidth,
              onSelectNav: (id: string) => {
                if (id === '__settings__') {
                  if (this.onOpenSettings) {
                    this.onOpenSettings();
                  }
                } else if (this.onSelectNav) {
                  this.onSelectNav(id);
                }
              }
            })
          }
        }
        .width('100%')
        .height('100%')
      } else {
        this.renderDesktopOrRailShell()
      }
    }
    .width('100%')
    .height('100%')
    .direction(resolveLuxDirection(this.activeLocale()))
    .backgroundColor(this.palette.bgCanvas)
    .opacity(LuxHarmonyOptics.solidAlpha)
    .onKeyEvent((event: KeyEvent) => {
      if (
        this.effectiveFormFactor() === 'pc2in1' &&
        event.type === KeyType.Down &&
        event.keyCode === 2027 &&
        this.onOpenCommandPalette
      ) {
        this.onOpenCommandPalette();
      }
    })
    .onAreaChange((_oldArea: Area, newArea: Area) => {
      const nextWidth: number = Number(newArea.width);
      if (nextWidth > 0 && nextWidth !== this.viewportWidth) {
        this.viewportWidth = nextWidth;
      }
    })
  }
}
