/**
 * GeneralSettingsPage.ets — Universal Settings Template #1: General (v2.0 SSOT).
 *
 * Single compact grouped card:
 * 1. Appearance: System | Light | Dark (28vp LuxSegmentedControl)
 * 2. Language: ALL 30 locales from generated LuxLocaleCatalog inside a TRUE floating
 *    LuxAdaptiveMenu (.bindPopup on PC/Tablet, Bottom Sheet on Phone — never inline!)
 * 3. Launch at Login: monochrome LuxSwitch
 * 4. Start Minimized to Tray (silentLaunchToTray): monochrome LuxSwitch
 * Plus Accessibility high-contrast & reduced-motion card.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxButton } from '../components/LuxButton';
import { LuxCard } from '../components/LuxCard';
import { LuxListRow } from '../components/LuxListRow';
import { LuxAdaptiveMenu, LuxPopMenuItem } from '../components/LuxPopMenu';
import { LuxSegmentedControl, LuxSegmentOption } from '../components/LuxSegmentedControl';
import { LuxSwitch } from '../components/LuxSwitch';
import { luxUiText } from '../tokens/LuxHarmonyI18n';
import {
  isLuxLocaleRtl,
  LUX_LOCALE_CODE_KEY,
  LuxLocaleCatalog,
  LuxLocaleInfo,
  luxStr,
  resolveLocaleNativeLabel
} from '../tokens/LuxLocale';
import { LuxContrastMode, LuxThemeMode } from '../tokens/LuxTheme';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';

@Component
export struct GeneralSettingsPage {
  @Prop themeMode: LuxThemeMode = 'system';
  @Prop contrastMode: LuxContrastMode = 'standard';
  @Prop reducedMotion: boolean = false;
  @Prop languageId: string = 'zh-Hans';
  @Prop launchAtLogin: boolean = true;
  @Prop silentLaunchToTray: boolean = true;
  @Prop isPhone: boolean = false;
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @StorageProp(LUX_LOCALE_CODE_KEY) private appLocale: string = 'zh-Hans';

  onChangeThemeMode?: (mode: LuxThemeMode) => void;
  onChangeContrastMode?: (mode: LuxContrastMode) => void;
  onChangeReducedMotion?: (enabled: boolean) => void;
  onChangeLanguage?: (langId: string) => void;
  onChangeLaunchAtLogin?: (enabled: boolean) => void;
  onChangeSilentLaunch?: (enabled: boolean) => void;

  @State private languageMenuOpen: boolean = false;

  private activeLocale(): string {
    return this.languageId.length > 0 ? this.languageId : this.appLocale;
  }

  private appearanceOptions(): LuxSegmentOption[] {
    const lc: string = this.activeLocale();
    return [
      { id: 'system', label: luxStr(lc, 'themeSystem') },
      { id: 'light', label: luxStr(lc, 'themeLight') },
      { id: 'dark', label: luxStr(lc, 'themeDark') }
    ];
  }

  private currentLanguageLabel(): string {
    return resolveLocaleNativeLabel(this.languageId, this.activeLocale());
  }

  private buildAll30LocaleMenuItems(): LuxPopMenuItem[] {
    const normalizedCurrent: string = LuxLocaleCatalog.normalize(this.languageId);
    const lc: string = this.activeLocale();
    const all: readonly LuxLocaleInfo[] = LuxLocaleCatalog.all;
    const items: LuxPopMenuItem[] = [];
    for (let i = 0; i < all.length; i++) {
      const info: LuxLocaleInfo = all[i];
      items.push({
        id: info.code,
        label: info.code === 'system' ? luxStr(lc, 'languageSystem') : info.nativeName,
        selected: info.code === normalizedCurrent
      });
    }
    return items;
  }

  build() {
    Scroll() {
      Column({ space: LuxMetrics.space5 }) {
        Column({ space: LuxMetrics.space1 }) {
          Text(luxStr(this.activeLocale(), 'settingsGeneral'))
            .width('100%')
            .textAlign(TextAlign.Start)
            .fontSize(LuxTypography.pageTitleSize)
            .fontWeight(FontWeight.Medium)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textPrimary)
          Text(luxStr(this.activeLocale(), 'settingsGeneralSubtitle'))
            .width('100%')
            .textAlign(TextAlign.Start)
            .fontSize(LuxTypography.captionSize)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textSecondary)
        }
        .direction(isLuxLocaleRtl(this.activeLocale()) ? Direction.Rtl : Direction.Ltr)
        .alignItems(HorizontalAlign.Start)
        .width('100%')

        // Single compact grouped card (SSOT sovereign.prefs.v1)
        LuxCard({
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          cardPadding: LuxMetrics.space2
        }) {
          LuxListRow({
            title: luxStr(this.activeLocale(), 'appearance'),
            subtitle: luxStr(this.activeLocale(), 'appearanceDesc'),
            showDivider: true,
            palette: this.palette,
            hairlineWidth: this.hairlineWidth
          }) {
            LuxSegmentedControl({
              options: this.appearanceOptions(),
              selectedId: this.themeMode,
              palette: this.palette,
              reducedMotion: this.reducedMotion,
              onSelect: (id: string) => {
                if (this.onChangeThemeMode) {
                  this.onChangeThemeMode(id as LuxThemeMode);
                }
              }
            })
          }

          LuxListRow({
            title: luxStr(this.activeLocale(), 'language'),
            subtitle: luxStr(this.activeLocale(), 'languageDesc'),
            showDivider: true,
            palette: this.palette,
            hairlineWidth: this.hairlineWidth
          }) {
            LuxAdaptiveMenu({
              open: this.languageMenuOpen,
              sheetTitle: luxStr(this.activeLocale(), 'language'),
              isPhone: this.isPhone,
              items: this.buildAll30LocaleMenuItems(),
              palette: this.palette,
              hairlineWidth: this.hairlineWidth,
              onOpenChange: (nextOpen: boolean) => {
                this.languageMenuOpen = nextOpen;
              },
              onSelect: (id: string) => {
                if (this.onChangeLanguage) {
                  this.onChangeLanguage(id);
                }
              }
            }) {
              LuxButton({
                label: this.currentLanguageLabel(),
                icon: 'chevronDown',
                variant: 'secondary',
                buttonSize: 'sm',
                palette: this.palette,
                hairlineWidth: this.hairlineWidth,
                onAction: () => {
                  this.languageMenuOpen = !this.languageMenuOpen;
                }
              })
            }
          }

          LuxListRow({
            title: luxStr(this.activeLocale(), 'launchAtLogin'),
            subtitle: luxStr(this.activeLocale(), 'launchAtLoginDesc'),
            showDivider: true,
            palette: this.palette,
            hairlineWidth: this.hairlineWidth
          }) {
            LuxSwitch({
              checked: this.launchAtLogin,
              palette: this.palette,
              reducedMotion: this.reducedMotion,
              accessibilityLabel: luxStr(this.activeLocale(), 'launchAtLogin'),
              onToggle: (next: boolean) => {
                if (this.onChangeLaunchAtLogin) {
                  this.onChangeLaunchAtLogin(next);
                }
              }
            })
          }

          LuxListRow({
            title: luxStr(this.activeLocale(), 'silentLaunchToTray'),
            subtitle: luxStr(this.activeLocale(), 'silentLaunchToTrayDesc'),
            showDivider: false,
            palette: this.palette,
            hairlineWidth: this.hairlineWidth
          }) {
            LuxSwitch({
              checked: this.silentLaunchToTray,
              palette: this.palette,
              reducedMotion: this.reducedMotion,
              accessibilityLabel: luxStr(this.activeLocale(), 'silentLaunchToTray'),
              onToggle: (next: boolean) => {
                if (this.onChangeSilentLaunch) {
                  this.onChangeSilentLaunch(next);
                }
              }
            })
          }
        }

        // Accessibility & Display Optics card
        LuxCard({
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          cardPadding: LuxMetrics.space2
        }) {
          LuxListRow({
            title: luxUiText(this.activeLocale(), 'highContrast'),
            subtitle: luxUiText(this.activeLocale(), 'highContrastDesc'),
            showDivider: true,
            palette: this.palette,
            hairlineWidth: this.hairlineWidth
          }) {
            LuxSwitch({
              checked: this.contrastMode === 'high',
              palette: this.palette,
              reducedMotion: this.reducedMotion,
              accessibilityLabel: luxUiText(this.activeLocale(), 'highContrast'),
              onToggle: (next: boolean) => {
                if (this.onChangeContrastMode) {
                  this.onChangeContrastMode(next ? 'high' : 'standard');
                }
              }
            })
          }

          LuxListRow({
            title: luxUiText(this.activeLocale(), 'reducedMotion'),
            subtitle: luxUiText(this.activeLocale(), 'reducedMotionDesc'),
            showDivider: false,
            palette: this.palette,
            hairlineWidth: this.hairlineWidth
          }) {
            LuxSwitch({
              checked: this.reducedMotion,
              palette: this.palette,
              reducedMotion: this.reducedMotion,
              accessibilityLabel: luxUiText(this.activeLocale(), 'reducedMotion'),
              onToggle: (next: boolean) => {
                if (this.onChangeReducedMotion) {
                  this.onChangeReducedMotion(next);
                }
              }
            })
          }
        }
      }
      .width('100%')
      .constraintSize({ maxWidth: LuxMetrics.settingsMaxWidth })
      .padding(this.isPhone ? LuxMetrics.space4 : LuxMetrics.space6)
      .alignItems(HorizontalAlign.Start)
    }
    .align(Alignment.TopStart)
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }
}
