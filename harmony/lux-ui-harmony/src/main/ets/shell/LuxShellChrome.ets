/**
 * LuxShellChrome.ets — Modular Chrome Subcomponents for LuxShell (v2.0 SSOT).
 *
 * Contains:
 * - LuxSidebarNavRow: unified 36vp navigation item (expanded & centered rail modes)
 * - LuxSidebarFooter: Feedback -> Settings -> Dual-mounted Theme Control (localized 30 locales)
 * - LuxPhoneTopBar: Large Title header paradigm (zero desktop theme/settings clutter)
 * - LuxPhoneBottomBar: locked 22vp tab icons (LuxTokens.FormFactors.phoneTabIcon),
 *   52vp bar height + bottom safe inset, 10.5fp label, 3vp gap.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxBrandMotion } from '../components/LuxBrandMotion';
import { LuxIcon } from '../components/LuxIcon';
import { LuxBackButton } from '../components/LuxListRow';
import { LuxSegmentedControl } from '../components/LuxSegmentedControl';
import { isLuxLocaleRtl, LUX_IS_RTL_KEY, LUX_LOCALE_CODE_KEY, luxStr } from '../tokens/LuxLocale';
import { cycleLuxThemeMode, LuxThemeMode } from '../tokens/LuxTheme';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxHarmonyOptics,
  LuxIconMetrics,
  LuxMetrics,
  LuxTokens,
  LuxTypography
} from '../tokens/LuxTokens';
import {
  buildLuxThemeSegments,
  LUX_THEME_SEGMENTS,
  LuxNavItem,
  resolveThemeCycleIcon
} from './LuxShellTypes';

@Component
export struct LuxSidebarNavRow {
  @Prop item: LuxNavItem = { id: '', label: '', icon: 'home' };
  @Prop active: boolean = false;
  @Prop compactRail: boolean = false;
  @Prop isSettingsIcon: boolean = false;
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @StorageProp(LUX_IS_RTL_KEY) private appIsRtl: boolean = false;
  onTap?: () => void;

  @State private hovered: boolean = false;

  build() {
    Row({ space: this.compactRail ? LuxMetrics.space0 : LuxMetrics.space2 }) {
      LuxIcon({
        name: this.item.icon,
        iconSize: this.isSettingsIcon
          ? LuxIconMetrics.settingsNavIconSize
          : LuxIconMetrics.navIconSize,
        iconColor: this.active ? this.palette.textPrimary : this.palette.textSecondary
      })
      if (!this.compactRail) {
        Text(this.item.label)
          .textAlign(TextAlign.Start)
          .fontSize(LuxTypography.navItemSize)
          .fontWeight(this.active ? FontWeight.Medium : FontWeight.Regular)
          .fontFamily(LuxTypography.fontFamilySans)
          .fontColor(this.active ? this.palette.textPrimary : this.palette.textSecondary)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)
      }
    }
    .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
    .width(this.compactRail ? LuxMetrics.navItemHeight : '100%')
    .height(LuxMetrics.navItemHeight)
    .padding({
      left: this.compactRail ? LuxMetrics.space0 : LuxMetrics.btnSmPadX,
      right: this.compactRail ? LuxMetrics.space0 : LuxMetrics.btnSmPadX
    })
    .justifyContent(this.compactRail ? FlexAlign.Center : FlexAlign.Start)
    .alignItems(VerticalAlign.Center)
    .borderRadius(LuxMetrics.radiusControl)
    .backgroundColor(
      this.active
        ? this.palette.navActive
        : (this.hovered ? this.palette.navHover : this.palette.transparent)
    )
    .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.98 })
    .onHover((hovering: boolean) => {
      this.hovered = hovering;
    })
    .onClick(() => {
      if (this.onTap) {
        this.onTap();
      }
    })
  }
}

@Component
export struct LuxSidebarFooter {
  @Prop compactRail: boolean = false;
  @Prop inSettings: boolean = false;
  @Prop themeMode: LuxThemeMode = 'system';
  @Prop locale: string = 'zh-Hans';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop reducedMotion: boolean = false;
  @StorageProp(LUX_LOCALE_CODE_KEY) private appLocale: string = 'zh-Hans';
  onOpenFeedback?: () => void;
  onOpenSettings?: () => void;
  onChangeThemeMode?: (mode: LuxThemeMode) => void;

  @State private cycleHovered: boolean = false;

  private activeLocale(): string {
    return this.locale.length > 0 ? this.locale : this.appLocale;
  }

  build() {
    Column({ space: LuxMetrics.space1 }) {
      LuxSidebarNavRow({
        item: {
          id: '__feedback__',
          label: luxStr(this.activeLocale(), 'feedback'),
          icon: 'feedback'
        },
        active: false,
        compactRail: this.compactRail,
        palette: this.palette,
        onTap: () => {
          if (this.onOpenFeedback) {
            this.onOpenFeedback();
          }
        }
      })

      LuxSidebarNavRow({
        item: {
          id: '__settings__',
          label: luxStr(this.activeLocale(), 'settings'),
          icon: 'settings'
        },
        active: this.inSettings,
        compactRail: this.compactRail,
        palette: this.palette,
        onTap: () => {
          if (this.onOpenSettings) {
            this.onOpenSettings();
          }
        }
      })

      // Dual-mounted theme control: expanded 28vp bar + always-mounted centered single collapsed cycle button
      Column() {
        Column() {
          LuxSegmentedControl({
            options: this.activeLocale().length > 0
              ? buildLuxThemeSegments(this.activeLocale())
              : LUX_THEME_SEGMENTS,
            selectedId: this.themeMode,
            palette: this.palette,
            fullWidth: true,
            iconOnly: true,
            reducedMotion: this.reducedMotion,
            onSelect: (id: string) => {
              if (this.onChangeThemeMode) {
                this.onChangeThemeMode(id as LuxThemeMode);
              }
            }
          })
        }
        .width('100%')
        .padding({ top: LuxMetrics.space2 })
        .visibility(this.compactRail ? Visibility.None : Visibility.Visible)

        Row() {
          Row() {
            LuxIcon({
              name: resolveThemeCycleIcon(this.themeMode),
              iconSize: LuxIconMetrics.collapsedThemeIconSize,
              iconColor: this.palette.textSecondary
            })
          }
          .width(LuxMetrics.navItemHeight)
          .height(LuxMetrics.navItemHeight)
          .justifyContent(FlexAlign.Center)
          .alignItems(VerticalAlign.Center)
          .borderRadius(LuxMetrics.radiusControl)
          .backgroundColor(this.cycleHovered ? this.palette.navHover : this.palette.transparent)
          .border({ width: LuxMetrics.borderNone, color: this.palette.transparent })
          .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.96 })
          .accessibilityText(luxStr(this.activeLocale(), 'switchTheme'))
          .onHover((hovering: boolean) => {
            this.cycleHovered = hovering;
          })
          .onClick(() => {
            if (this.onChangeThemeMode) {
              this.onChangeThemeMode(cycleLuxThemeMode(this.themeMode));
            }
          })
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .visibility(this.compactRail ? Visibility.Visible : Visibility.None)
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .alignItems(this.compactRail ? HorizontalAlign.Center : HorizontalAlign.Start)
    .padding({
      top: LuxMetrics.space2,
      bottom: LuxMetrics.space3,
      left: this.compactRail ? LuxMetrics.space0 : LuxMetrics.space2,
      right: this.compactRail ? LuxMetrics.space0 : LuxMetrics.space2
    })
  }
}

@Component
export struct LuxPhoneTopBar {
  @Prop brandName: string = 'jvs';
  @Prop pageTitle: string = '';
  @Prop showBack: boolean = false;
  @Prop backLabel: string = '';
  @Prop locale: string = 'zh-Hans';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @Prop reducedMotion: boolean = false;
  @StorageProp(LUX_LOCALE_CODE_KEY) private appLocale: string = 'zh-Hans';
  onBack?: () => void;

  private activeLocale(): string {
    return this.locale.length > 0 ? this.locale : this.appLocale;
  }

  build() {
    Column({ space: LuxMetrics.space1 }) {
      if (this.showBack) {
        Row({ space: LuxMetrics.space2 }) {
          LuxBackButton({
            label: this.backLabel.length > 0
              ? this.backLabel
              : luxStr(this.activeLocale(), 'back'),
            palette: this.palette,
            onBack: () => {
              if (this.onBack) {
                this.onBack();
              }
            }
          })
          Blank()
        }
        .width('100%')
        .direction(isLuxLocaleRtl(this.activeLocale()) ? Direction.Rtl : Direction.Ltr)
        .height(LuxHarmonyOptics.topBandOpaqueGuardHeight)
        .padding({ left: LuxMetrics.space2, right: LuxMetrics.space4 })
        .alignItems(VerticalAlign.Center)

        if (this.pageTitle.length > 0) {
          Text(this.pageTitle)
            .textAlign(TextAlign.Start)
            .direction(isLuxLocaleRtl(this.activeLocale()) ? Direction.Rtl : Direction.Ltr)
            .fontSize(LuxTypography.displaySize)
            .fontWeight(FontWeight.Medium)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textPrimary)
            .width('100%')
            .padding({
              left: LuxMetrics.space4,
              right: LuxMetrics.space4,
              bottom: LuxMetrics.space2
            })
        }
      } else {
        Row() {
          Row({ space: LuxMetrics.space2 }) {
            LuxBrandMotion({
              brandSize: LuxIconMetrics.orbBrandSize,
              palette: this.palette,
              reducedMotion: this.reducedMotion
            })
            Text(this.pageTitle.length > 0 ? this.pageTitle : this.brandName)
              .fontSize(LuxTypography.pageTitleSize)
              .fontWeight(FontWeight.Medium)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textPrimary)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .direction(isLuxLocaleRtl(this.activeLocale()) ? Direction.Rtl : Direction.Ltr)
          .alignItems(VerticalAlign.Center)

          Blank()
        }
        .width('100%')
        .direction(isLuxLocaleRtl(this.activeLocale()) ? Direction.Rtl : Direction.Ltr)
        .height(LuxHarmonyOptics.topBandOpaqueGuardHeight)
        .padding({ left: LuxMetrics.space4, right: LuxMetrics.space4 })
        .alignItems(VerticalAlign.Center)
      }
    }
    .width('100%')
    .backgroundColor(this.palette.bgCanvas)
    .opacity(LuxHarmonyOptics.solidAlpha)
    .border({
      width: { bottom: this.hairlineWidth },
      color: this.palette.border
    })
  }
}

@Component
export struct LuxPhoneBottomBar {
  @Prop navItems: LuxNavItem[] = [];
  @Prop activeNavId: string = '';
  @Prop bottomSafeInsetVp: number = 0;
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @StorageProp(LUX_IS_RTL_KEY) private appIsRtl: boolean = false;
  onSelectNav?: (id: string) => void;

  build() {
    Column() {
      Row() {
        ForEach(
          this.navItems,
          (item: LuxNavItem) => {
            Column({ space: LuxTokens.FormFactors.phoneTabItemGap }) {
              LuxIcon({
                name: item.icon,
                iconSize: LuxTokens.FormFactors.phoneTabIcon,
                iconColor: item.id === this.activeNavId
                  ? this.palette.textPrimary
                  : this.palette.textMuted
              })
              Text(item.label)
                .fontSize(LuxTypography.phoneTabLabelSize)
                .fontWeight(item.id === this.activeNavId ? FontWeight.Medium : FontWeight.Regular)
                .fontFamily(LuxTypography.fontFamilySans)
                .fontColor(
                  item.id === this.activeNavId
                    ? this.palette.textPrimary
                    : this.palette.textMuted
                )
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .layoutWeight(1)
            .height(LuxTokens.FormFactors.phoneTabBarHeight)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.96 })
            .onClick(() => {
              if (this.onSelectNav) {
                this.onSelectNav(item.id);
              }
            })
          },
          (item: LuxNavItem) => `${item.id}_${item.label}`
        )
      }
      .width('100%')
      .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
      .height(LuxTokens.FormFactors.phoneTabBarHeight)
    }
    .width('100%')
    .padding({ bottom: this.bottomSafeInsetVp })
    .backgroundColor(this.palette.bgSidebar)
    .opacity(LuxHarmonyOptics.solidAlpha)
    .border({
      width: { top: this.hairlineWidth },
      color: this.palette.border
    })
  }
}
