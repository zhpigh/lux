/**
 * LuxShell.ets — 4-Form-Factor Adaptive HarmonyOS NEXT Application Shell.
 *
 * Adaptive modes:
 * 1. Phone (< 600vp): Single-stack + opaque 3.5x DPR top-band guard + neutral bottom tab bar.
 * 2. Foldable (600-899vp) & Tablet (900-1119vp): Dual-column 72vp navigation rail.
 * 3. PC 2in1 (>= 1120vp): Resizable main sidebar (156vp / 72vp) + resizable settings sidebar
 *    (184vp default, 156-260vp drag, zero duplicate footer) + persistent centered theme button.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxBrandMotion } from '../components/LuxBrandMotion';
import { LuxButton } from '../components/LuxButton';
import { LuxBackButton } from '../components/LuxListRow';
import { LuxThemeMode } from '../tokens/LuxTheme';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxHarmonyOptics,
  LuxIconMetrics,
  LuxMetrics,
  LuxTypography,
  LuxZIndex
} from '../tokens/LuxTokens';
import {
  LuxPhoneBottomBar,
  LuxPhoneTopBar,
  LuxSidebarFooter,
  LuxSidebarNavRow
} from './LuxShellChrome';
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
  @Prop themeMode: LuxThemeMode = 'system';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @Prop reducedMotion: boolean = false;
  @Prop formFactorOverride?: LuxFormFactor = undefined;
  @Prop hidePhoneBottomBar: boolean = false;
  @Prop keyboardOpen: boolean = false;
  @BuilderParam mainContent: () => void = this.defaultContent;

  onSelectNav?: (id: string) => void;
  onSelectSettings?: (id: string) => void;
  onOpenSettings?: () => void;
  onCloseSettings?: () => void;
  onOpenFeedback?: () => void;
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

  private effectiveFormFactor(): LuxFormFactor {
    if (this.formFactorOverride !== undefined) {
      return this.formFactorOverride;
    }
    return resolveLuxFormFactor(this.viewportWidth);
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
          })
          .onActionUpdate((event: GestureEvent) => {
            const nextWidth: number = this.dragStartWidth + event.offsetX;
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
          })
      )
    )
  }

  @Builder
  private renderDesktopOrRailShell() {
    Row() {
      if (this.inSettings) {
        // Resizable Settings Sidebar (184vp default / 156-260vp drag / zero duplicate footer)
        Column() {
          Row() {
            LuxBackButton({
              label: '返回',
              palette: this.palette,
              onBack: () => {
                if (this.onCloseSettings) {
                  this.onCloseSettings();
                }
              }
            })
          }
          .width('100%')
          .padding({
            top: LuxMetrics.space4,
            left: LuxMetrics.space3,
            right: LuxMetrics.space3,
            bottom: LuxMetrics.space3
          })

          Scroll() {
            Column({ space: LuxMetrics.space1 }) {
              ForEach(
                this.settingsItems,
                (item: LuxNavItem) => {
                  LuxSidebarNavRow({
                    item: item,
                    active: item.id === this.activeSettingsId,
                    compactRail: false,
                    isSettingsIcon: true,
                    palette: this.palette,
                    onTap: () => {
                      if (this.onSelectSettings) {
                        this.onSelectSettings(item.id);
                      }
                    }
                  })
                },
                (item: LuxNavItem) => item.id
              )
            }
            .width('100%')
            .padding({ left: LuxMetrics.space2, right: LuxMetrics.space2 })
          }
          .align(Alignment.TopStart)
          .layoutWeight(1)
          .scrollBar(BarState.Off)
        }
        .width(this.settingsSidebarWidth)
        .height('100%')
        .backgroundColor(this.palette.bgSidebar)
        .opacity(LuxHarmonyOptics.solidAlpha)

        this.renderResizer(true)
      } else {
        // PC 2in1 Draggable Sidebar (156/72vp) or Foldable/Tablet 72vp Rail
        Column() {
          Row({ space: LuxMetrics.space2 }) {
            LuxBrandMotion({
              brandSize: LuxIconMetrics.orbBrandSize,
              palette: this.palette,
              reducedMotion: this.reducedMotion
            })

            if (!this.isCollapsedVisual()) {
              Text(this.brandName)
                .fontSize(LuxTypography.bodySize)
                .fontWeight(FontWeight.Medium)
                .fontFamily(LuxTypography.fontFamilySans)
                .fontColor(this.palette.textPrimary)
                .layoutWeight(1)
            }

            if (this.effectiveFormFactor() === 'pc2in1' && !this.isCollapsedVisual()) {
              LuxButton({
                icon: 'sidebarToggle',
                iconOnly: true,
                variant: 'ghost',
                buttonSize: 'sm',
                palette: this.palette,
                onAction: () => {
                  this.sidebarCollapsed = !this.sidebarCollapsed;
                }
              })
            }
          }
          .width('100%')
          .height(LuxMetrics.touchMinHeight)
          .padding({
            left: this.isCollapsedVisual() ? LuxMetrics.space0 : LuxMetrics.space3,
            right: this.isCollapsedVisual() ? LuxMetrics.space0 : LuxMetrics.space2
          })
          .justifyContent(this.isCollapsedVisual() ? FlexAlign.Center : FlexAlign.Start)
          .alignItems(VerticalAlign.Center)

          if (this.effectiveFormFactor() === 'pc2in1' && this.isCollapsedVisual()) {
            Row() {
              LuxButton({
                icon: 'sidebarToggle',
                iconOnly: true,
                variant: 'ghost',
                buttonSize: 'sm',
                palette: this.palette,
                onAction: () => {
                  this.sidebarCollapsed = false;
                }
              })
            }
            .width('100%')
            .justifyContent(FlexAlign.Center)
            .padding({ bottom: LuxMetrics.space2 })
          }

          Scroll() {
            Column({ space: LuxMetrics.space1 }) {
              ForEach(
                this.navItems,
                (item: LuxNavItem) => {
                  LuxSidebarNavRow({
                    item: item,
                    active: item.id === this.activeNavId,
                    compactRail: this.isCollapsedVisual(),
                    palette: this.palette,
                    onTap: () => {
                      if (this.onSelectNav) {
                        this.onSelectNav(item.id);
                      }
                    }
                  })
                },
                (item: LuxNavItem) => item.id
              )
            }
            .width('100%')
            .alignItems(
              this.isCollapsedVisual() ? HorizontalAlign.Center : HorizontalAlign.Start
            )
            .padding({
              left: this.isCollapsedVisual() ? LuxMetrics.space0 : LuxMetrics.space2,
              right: this.isCollapsedVisual() ? LuxMetrics.space0 : LuxMetrics.space2
            })
          }
          .align(Alignment.TopStart)
          .layoutWeight(1)
          .scrollBar(BarState.Off)

          LuxSidebarFooter({
            compactRail: this.isCollapsedVisual(),
            inSettings: this.inSettings,
            themeMode: this.themeMode,
            palette: this.palette,
            reducedMotion: this.reducedMotion,
            onOpenFeedback: this.onOpenFeedback,
            onOpenSettings: this.onOpenSettings,
            onChangeThemeMode: this.onChangeThemeMode
          })
        }
        .width(this.currentMainSidebarWidth())
        .height('100%')
        .backgroundColor(this.palette.bgSidebar)
        .opacity(LuxHarmonyOptics.solidAlpha)

        if (this.effectiveFormFactor() === 'pc2in1') {
          this.renderResizer(false)
        } else {
          Row()
            .width(this.hairlineWidth)
            .height('100%')
            .backgroundColor(this.palette.border)
        }
      }

      // Main Canvas: 100% solid opaque (#0A0A0A Dark / #FAFAFB Light)
      Column() {
        this.mainContent()
      }
      .layoutWeight(1)
      .height('100%')
      .backgroundColor(this.palette.bgCanvas)
      .opacity(LuxHarmonyOptics.solidAlpha)
    }
    .width('100%')
    .height('100%')
  }

  build() {
    Column() {
      if (this.effectiveFormFactor() === 'phone') {
        Column() {
          LuxPhoneTopBar({
            brandName: this.brandName,
            inSettings: this.inSettings,
            themeMode: this.themeMode,
            palette: this.palette,
            hairlineWidth: this.hairlineWidth,
            reducedMotion: this.reducedMotion,
            onCloseSettings: this.onCloseSettings,
            onOpenSettings: this.onOpenSettings,
            onChangeThemeMode: this.onChangeThemeMode
          })

          Column() {
            this.mainContent()
          }
          .layoutWeight(1)
          .width('100%')
          .backgroundColor(this.palette.bgCanvasMobileGrouped)
          .opacity(LuxHarmonyOptics.solidAlpha)

          if (!this.inSettings && !this.hidePhoneBottomBar && !this.keyboardOpen) {
            LuxPhoneBottomBar({
              navItems: this.navItems,
              activeNavId: this.activeNavId,
              palette: this.palette,
              hairlineWidth: this.hairlineWidth,
              onSelectNav: this.onSelectNav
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
    .backgroundColor(this.palette.bgCanvas)
    .opacity(LuxHarmonyOptics.solidAlpha)
    .onAreaChange((_oldArea: Area, newArea: Area) => {
      const nextWidth: number = Number(newArea.width);
      if (nextWidth > 0 && nextWidth !== this.viewportWidth) {
        this.viewportWidth = nextWidth;
      }
    })
  }
}
