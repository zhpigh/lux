/**
 * LuxShellSidebars.ets — Modular Sidebar & Settings Sidebar Subcomponents for LuxShell.
 *
 * Keeps LuxShell.ets strictly <= 400 lines while providing:
 * - LuxMainSidebarPane: PC 2in1 156/72vp collapsible sidebar & Tablet 72vp rail
 * - LuxSettingsSidebarPane: 184vp (156-260vp draggable) settings sidebar
 *
 * License: MIT OR Apache-2.0
 */

import { LuxBrandMotion } from '../components/LuxBrandMotion';
import { LuxButton } from '../components/LuxButton';
import { LuxBackButton } from '../components/LuxListRow';
import { isLuxLocaleRtl, luxStr } from '../tokens/LuxLocale';
import { LuxThemeMode } from '../tokens/LuxTheme';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxHarmonyOptics,
  LuxIconMetrics,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';
import { LuxSidebarFooter, LuxSidebarNavRow } from './LuxShellChrome';
import { LuxNavItem } from './LuxShellTypes';

@Component
export struct LuxSettingsSidebarPane {
  @Prop settingsItems: LuxNavItem[] = [];
  @Prop activeSettingsId: string = '';
  @Prop sidebarWidth: number = LuxMetrics.settingsSidebarDefaultWidth;
  @Prop locale: string = 'zh-Hans';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  onCloseSettings?: () => void;
  onSelectSettings?: (id: string) => void;

  build() {
    Column() {
      Row() {
        LuxBackButton({
          label: luxStr(this.locale, 'back'),
          palette: this.palette,
          onBack: () => {
            if (this.onCloseSettings) {
              this.onCloseSettings();
            }
          }
        })
      }
      .width('100%')
      .direction(isLuxLocaleRtl(this.locale) ? Direction.Rtl : Direction.Ltr)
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
            (item: LuxNavItem) => `${item.id}_${item.label}`
          )
        }
        .width('100%')
        .padding({ left: LuxMetrics.space2, right: LuxMetrics.space2 })
      }
      .align(Alignment.TopStart)
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width(this.sidebarWidth)
    .height('100%')
    .backgroundColor(this.palette.bgSidebar)
    .opacity(LuxHarmonyOptics.solidAlpha)
  }
}

@Component
export struct LuxMainSidebarPane {
  @Prop brandName: string = 'jvs';
  @Prop navItems: LuxNavItem[] = [];
  @Prop activeNavId: string = '';
  @Prop inSettings: boolean = false;
  @Prop isPc2in1: boolean = true;
  @Prop compactRail: boolean = false;
  @Prop sidebarWidth: number = LuxMetrics.sidebarExpandedWidth;
  @Prop themeMode: LuxThemeMode = 'system';
  @Prop locale: string = 'zh-Hans';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop reducedMotion: boolean = false;

  onToggleCollapse?: () => void;
  onSelectNav?: (id: string) => void;
  onOpenFeedback?: () => void;
  onOpenSettings?: () => void;
  onChangeThemeMode?: (mode: LuxThemeMode) => void;

  build() {
    Column() {
      Row({ space: LuxMetrics.space2 }) {
        LuxBrandMotion({
          brandSize: LuxIconMetrics.orbBrandSize,
          palette: this.palette,
          reducedMotion: this.reducedMotion
        })

        if (!this.compactRail) {
          Text(this.brandName)
            .fontSize(LuxTypography.bodySize)
            .fontWeight(FontWeight.Medium)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textPrimary)
            .layoutWeight(1)
        }

        if (this.isPc2in1 && !this.compactRail) {
          LuxButton({
            icon: 'sidebarCollapse',
            iconOnly: true,
            variant: 'ghost',
            buttonSize: 'sm',
            palette: this.palette,
            onAction: () => {
              if (this.onToggleCollapse) {
                this.onToggleCollapse();
              }
            }
          })
        }
      }
      .width('100%')
      .direction(isLuxLocaleRtl(this.locale) ? Direction.Rtl : Direction.Ltr)
      .height(LuxMetrics.touchMinHeight)
      .padding({
        left: this.compactRail ? LuxMetrics.space0 : LuxMetrics.space3,
        right: this.compactRail ? LuxMetrics.space0 : LuxMetrics.space2
      })
      .justifyContent(this.compactRail ? FlexAlign.Center : FlexAlign.Start)
      .alignItems(VerticalAlign.Center)

      if (this.isPc2in1 && this.compactRail) {
        Row() {
          LuxButton({
            icon: 'sidebarCollapse',
            iconOnly: true,
            variant: 'ghost',
            buttonSize: 'sm',
            palette: this.palette,
            onAction: () => {
              if (this.onToggleCollapse) {
                this.onToggleCollapse();
              }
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
                compactRail: this.compactRail,
                palette: this.palette,
                onTap: () => {
                  if (this.onSelectNav) {
                    this.onSelectNav(item.id);
                  }
                }
              })
            },
            (item: LuxNavItem) => `${item.id}_${item.label}`
          )
        }
        .width('100%')
        .alignItems(this.compactRail ? HorizontalAlign.Center : HorizontalAlign.Start)
        .padding({
          left: this.compactRail ? LuxMetrics.space0 : LuxMetrics.space2,
          right: this.compactRail ? LuxMetrics.space0 : LuxMetrics.space2
        })
      }
      .align(Alignment.TopStart)
      .layoutWeight(1)
      .scrollBar(BarState.Off)

      LuxSidebarFooter({
        compactRail: this.compactRail,
        inSettings: this.inSettings,
        themeMode: this.themeMode,
        locale: this.locale,
        palette: this.palette,
        reducedMotion: this.reducedMotion,
        onOpenFeedback: this.onOpenFeedback,
        onOpenSettings: this.onOpenSettings,
        onChangeThemeMode: this.onChangeThemeMode
      })
    }
    .width(this.sidebarWidth)
    .height('100%')
    .backgroundColor(this.palette.bgSidebar)
    .opacity(LuxHarmonyOptics.solidAlpha)
  }
}
