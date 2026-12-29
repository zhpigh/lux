/**
 * GeneralSettingsPage.ets — Universal Settings Template #1: General (通用).
 *
 * Single compact grouped card:
 * 1. Appearance: 系统 (default) | 浅色 | 深色 (28vp LuxSegmentedControl)
 * 2. Language: native self-name dropdown (LuxPopMenu, 100% solid opaque)
 * 3. Launch at Login: Strategy-B monochrome LuxSwitch
 * Plus Accessibility high-contrast & reduced-motion controls.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxButton } from '../components/LuxButton';
import { LuxCard } from '../components/LuxCard';
import { LuxListRow } from '../components/LuxListRow';
import { LuxPopMenu, LuxPopMenuItem } from '../components/LuxPopMenu';
import { LuxSegmentedControl, LuxSegmentOption } from '../components/LuxSegmentedControl';
import { LuxSwitch } from '../components/LuxSwitch';
import { LuxContrastMode, LuxThemeMode } from '../tokens/LuxTheme';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';

const APPEARANCE_OPTIONS: LuxSegmentOption[] = [
  { id: 'system', label: '系统' },
  { id: 'light', label: '浅色' },
  { id: 'dark', label: '深色' }
];

const LANGUAGE_ITEMS: LuxPopMenuItem[] = [
  { id: 'zh-CN', label: '简体中文' },
  { id: 'zh-TW', label: '繁體中文' },
  { id: 'en-US', label: 'English' },
  { id: 'ja-JP', label: '日本語' },
  { id: 'ko-KR', label: '한국어' }
];

@Component
export struct GeneralSettingsPage {
  @Prop themeMode: LuxThemeMode = 'system';
  @Prop contrastMode: LuxContrastMode = 'standard';
  @Prop reducedMotion: boolean = false;
  @Prop languageId: string = 'zh-CN';
  @Prop launchAtLogin: boolean = true;
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;

  onChangeThemeMode?: (mode: LuxThemeMode) => void;
  onChangeContrastMode?: (mode: LuxContrastMode) => void;
  onChangeReducedMotion?: (enabled: boolean) => void;
  onChangeLanguage?: (langId: string) => void;
  onChangeLaunchAtLogin?: (enabled: boolean) => void;

  @State private languageMenuOpen: boolean = false;

  private currentLanguageLabel(): string {
    for (let i = 0; i < LANGUAGE_ITEMS.length; i++) {
      if (LANGUAGE_ITEMS[i].id === this.languageId) {
        return LANGUAGE_ITEMS[i].label;
      }
    }
    return LANGUAGE_ITEMS[0].label;
  }

  private languageMenuItemsWithSelection(): LuxPopMenuItem[] {
    return LANGUAGE_ITEMS.map((item: LuxPopMenuItem): LuxPopMenuItem => {
      return {
        id: item.id,
        label: item.label,
        selected: item.id === this.languageId
      };
    });
  }

  build() {
    Scroll() {
      Column({ space: LuxMetrics.space5 }) {
        Column({ space: LuxMetrics.space1 }) {
          Text('通用')
            .fontSize(LuxTypography.pageTitleSize)
            .fontWeight(FontWeight.Medium)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textPrimary)
          Text('外观、语言与基础启动偏好。')
            .fontSize(LuxTypography.captionSize)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textSecondary)
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')

        // Single compact grouped card (SSOT sovereign.prefs.v1)
        LuxCard({
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          cardPadding: LuxMetrics.space2
        }) {
          LuxListRow({
            title: '外观',
            subtitle: '系统默认自动同步深浅色，应用内标志实时跟随。',
            showDivider: true,
            palette: this.palette,
            hairlineWidth: this.hairlineWidth
          }) {
            LuxSegmentedControl({
              options: APPEARANCE_OPTIONS,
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
            title: '语言',
            subtitle: '切换后立即热生效，无需重启。',
            showDivider: true,
            palette: this.palette,
            hairlineWidth: this.hairlineWidth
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

          if (this.languageMenuOpen) {
            Row() {
              Blank()
              LuxPopMenu({
                visible: this.languageMenuOpen,
                items: this.languageMenuItemsWithSelection(),
                palette: this.palette,
                hairlineWidth: this.hairlineWidth,
                onSelect: (id: string) => {
                  if (this.onChangeLanguage) {
                    this.onChangeLanguage(id);
                  }
                },
                onDismiss: () => {
                  this.languageMenuOpen = false;
                }
              })
            }
            .width('100%')
            .padding({ right: LuxMetrics.space3, bottom: LuxMetrics.space2 })
          }

          LuxListRow({
            title: '开机自启',
            subtitle: '登录设备后自动在后台静默就绪。',
            showDivider: false,
            palette: this.palette,
            hairlineWidth: this.hairlineWidth
          }) {
            LuxSwitch({
              checked: this.launchAtLogin,
              palette: this.palette,
              reducedMotion: this.reducedMotion,
              accessibilityLabel: '开机自启',
              onToggle: (next: boolean) => {
                if (this.onChangeLaunchAtLogin) {
                  this.onChangeLaunchAtLogin(next);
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
            title: '高对比度模式',
            subtitle: '增强文字与边框对比度，适配户外强光与无障碍视觉。',
            showDivider: true,
            palette: this.palette,
            hairlineWidth: this.hairlineWidth
          }) {
            LuxSwitch({
              checked: this.contrastMode === 'high',
              palette: this.palette,
              reducedMotion: this.reducedMotion,
              accessibilityLabel: '高对比度模式',
              onToggle: (next: boolean) => {
                if (this.onChangeContrastMode) {
                  this.onChangeContrastMode(next ? 'high' : 'standard');
                }
              }
            })
          }

          LuxListRow({
            title: '减弱动态效果',
            subtitle: '关闭位移与缩放弹簧，降低视觉干扰。',
            showDivider: false,
            palette: this.palette,
            hairlineWidth: this.hairlineWidth
          }) {
            LuxSwitch({
              checked: this.reducedMotion,
              palette: this.palette,
              reducedMotion: this.reducedMotion,
              accessibilityLabel: '减弱动态效果',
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
      .padding(LuxMetrics.space6)
      .alignItems(HorizontalAlign.Start)
    }
    .align(Alignment.TopStart)
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }
}
