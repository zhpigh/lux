/**
 * LuxShowcasePage.ets — Interactive HarmonyOS NEXT Showcase for @lux-ui/harmony.
 *
 * Demonstrates:
 * - 4-form-factor LuxShell (Phone / Foldable / Tablet / PC 2in1)
 * - Dark / Light / High Contrast live theme switching
 * - All 14 core ArkUI components, 7 universal settings templates, and 7 native slots
 *
 * License: MIT OR Apache-2.0
 */

import { LuxBrandMotion } from '../components/LuxBrandMotion';
import { LuxButton } from '../components/LuxButton';
import { LuxCard } from '../components/LuxCard';
import { LuxModal } from '../components/LuxModal';
import { LuxPopMenu, LuxPopMenuItem } from '../components/LuxPopMenu';
import { LuxProgressBar } from '../components/LuxProgressBar';
import { LuxSegmentedControl, LuxSegmentOption } from '../components/LuxSegmentedControl';
import { LuxSheet } from '../components/LuxSheet';
import { LuxStatusDot } from '../components/LuxStatusDot';
import { LuxSwitch } from '../components/LuxSwitch';
import { LuxTextInput } from '../components/LuxTextInput';
import { LuxToast } from '../components/LuxToast';
import { LUX_UNIVERSAL_SETTINGS_TABS, LuxSettingsTabId } from '../settings/LuxSettingsTypes';
import { LuxShell } from '../shell/LuxShell';
import { LuxFormFactor, LuxNavItem } from '../shell/LuxShellTypes';
import { DualPaneMessagingSlot } from '../slots/DualPaneMessagingSlot';
import {
  LuxContrastMode,
  LuxThemeMode,
  resolveLuxHairlineWidth,
  resolveLuxPalette
} from '../tokens/LuxTheme';
import { LuxColorPalette, LuxMetrics, LuxTypography } from '../tokens/LuxTokens';
import { LuxShowcaseSettingsHost, LuxShowcaseSlotsGallery } from './LuxShowcaseSections';

const SHOWCASE_NAV: LuxNavItem[] = [
  { id: 'components', label: '核心组件', icon: 'home' },
  { id: 'slots', label: '原生槽位', icon: 'activity' },
  { id: 'messages', label: '双栏消息', icon: 'message' }
];

const FORM_FACTOR_OPTIONS: LuxSegmentOption[] = [
  { id: 'phone', label: '手机' },
  { id: 'foldable', label: '折叠' },
  { id: 'tablet', label: '平板' },
  { id: 'pc2in1', label: 'PC 2in1' }
];

const DEMO_MENU_ITEMS: LuxPopMenuItem[] = [
  { id: 'copy', label: '复制链接', icon: 'copy', shortcut: 'Ctrl+C' },
  { id: 'refresh', label: '刷新状态', icon: 'refresh', selected: true },
  { id: 'remove', label: '移除节点', icon: 'close', danger: true }
];

@Entry
@Component
export struct LuxShowcasePage {
  @State private themeMode: LuxThemeMode = 'dark';
  @State private contrastMode: LuxContrastMode = 'standard';
  @State private reducedMotion: boolean = false;
  @State private languageId: string = 'zh-CN';
  @State private launchAtLogin: boolean = true;

  @State private formFactor: LuxFormFactor = 'pc2in1';
  @State private activeNavId: string = 'components';
  @State private inSettings: boolean = false;
  @State private activeSettingsId: LuxSettingsTabId = 'general';

  @State private switchChecked: boolean = true;
  @State private sampleInput: string = '';
  @State private popMenuOpen: boolean = false;
  @State private modalOpen: boolean = false;
  @State private sheetOpen: boolean = false;
  @State private toastVisible: boolean = false;
  @State private toastMessage: string = '';

  private currentPalette(): LuxColorPalette {
    return resolveLuxPalette(this.themeMode, true, this.contrastMode);
  }

  private currentHairline(): number {
    return resolveLuxHairlineWidth(this.contrastMode);
  }

  private showToast(msg: string): void {
    this.toastMessage = msg;
    this.toastVisible = true;
  }

  @Builder
  private renderComponentsGallery() {
    Scroll() {
      Column({ space: LuxMetrics.space4 }) {
        Row({ space: LuxMetrics.space3 }) {
          Text('lux-ui 鸿蒙原生组件总览')
            .fontSize(LuxTypography.pageTitleSize)
            .fontWeight(FontWeight.Medium)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.currentPalette().textPrimary)
            .layoutWeight(1)

          LuxSegmentedControl({
            options: FORM_FACTOR_OPTIONS,
            selectedId: this.formFactor,
            palette: this.currentPalette(),
            reducedMotion: this.reducedMotion,
            onSelect: (id: string) => {
              this.formFactor = id as LuxFormFactor;
            }
          })
        }
        .width('100%')

        LuxCard({
          palette: this.currentPalette(),
          hairlineWidth: this.currentHairline()
        }) {
          Column({ space: LuxMetrics.space3 }) {
            Row({ space: LuxMetrics.space2 }) {
              LuxBrandMotion({
                brandSize: LuxMetrics.navItemHeight,
                palette: this.currentPalette(),
                reducedMotion: this.reducedMotion,
                onBrandClick: () => {
                  this.showToast('380ms 白泽灵兽动效已播放');
                }
              })
              LuxButton({
                label: '24vp XS',
                variant: 'secondary',
                buttonSize: 'xs',
                palette: this.currentPalette(),
                hairlineWidth: this.currentHairline()
              })
              LuxButton({
                label: '28vp SM',
                variant: 'secondary',
                buttonSize: 'sm',
                palette: this.currentPalette(),
                hairlineWidth: this.currentHairline()
              })
              LuxButton({
                label: '主操作 CTA',
                variant: 'primary',
                buttonSize: 'md',
                palette: this.currentPalette(),
                onAction: () => {
                  this.modalOpen = true;
                }
              })
              LuxSwitch({
                checked: this.switchChecked,
                palette: this.currentPalette(),
                reducedMotion: this.reducedMotion,
                onToggle: (next: boolean) => {
                  this.switchChecked = next;
                }
              })
              LuxStatusDot({ tone: 'success', palette: this.currentPalette() })
              LuxStatusDot({ tone: 'warning', palette: this.currentPalette() })
              LuxStatusDot({ tone: 'danger', palette: this.currentPalette() })
            }
            .width('100%')

            LuxTextInput({
              value: this.sampleInput,
              placeholder: '输入关键词或指令…',
              leadingIcon: 'search',
              palette: this.currentPalette(),
              hairlineWidth: this.currentHairline(),
              onValueChange: (val: string) => {
                this.sampleInput = val;
              }
            })

            LuxProgressBar({
              percent: 72,
              palette: this.currentPalette(),
              quotaMode: true,
              label: '额度',
              valueText: '剩 72%',
              resetHint: '· 3.5× 实底校验通过'
            })

            Row({ space: LuxMetrics.space2 }) {
              LuxButton({
                label: '实底 PopMenu',
                variant: 'secondary',
                buttonSize: 'sm',
                palette: this.currentPalette(),
                hairlineWidth: this.currentHairline(),
                onAction: () => {
                  this.popMenuOpen = !this.popMenuOpen;
                }
              })
              LuxButton({
                label: '打开 Sheet',
                variant: 'secondary',
                buttonSize: 'sm',
                palette: this.currentPalette(),
                hairlineWidth: this.currentHairline(),
                onAction: () => {
                  this.sheetOpen = true;
                }
              })
            }

            LuxPopMenu({
              visible: this.popMenuOpen,
              items: DEMO_MENU_ITEMS,
              palette: this.currentPalette(),
              hairlineWidth: this.currentHairline(),
              onSelect: (id: string) => {
                this.showToast(`已选择菜单项：${id}`);
              },
              onDismiss: () => {
                this.popMenuOpen = false;
              }
            })
          }
          .width('100%')
        }
      }
      .width('100%')
      .constraintSize({ maxWidth: LuxMetrics.contentMaxWidth })
      .padding(LuxMetrics.space6)
    }
    .align(Alignment.TopStart)
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      LuxShell({
        brandName: 'jvs',
        navItems: SHOWCASE_NAV,
        activeNavId: this.activeNavId,
        settingsItems: LUX_UNIVERSAL_SETTINGS_TABS,
        activeSettingsId: this.activeSettingsId,
        inSettings: this.inSettings,
        themeMode: this.themeMode,
        palette: this.currentPalette(),
        hairlineWidth: this.currentHairline(),
        reducedMotion: this.reducedMotion,
        formFactorOverride: this.formFactor,
        hidePhoneBottomBar: this.modalOpen || this.sheetOpen,
        onSelectNav: (id: string) => {
          this.activeNavId = id;
        },
        onSelectSettings: (id: string) => {
          this.activeSettingsId = id as LuxSettingsTabId;
        },
        onOpenSettings: () => {
          this.inSettings = true;
        },
        onCloseSettings: () => {
          this.inSettings = false;
        },
        onOpenFeedback: () => {
          this.inSettings = true;
          this.activeSettingsId = 'about';
        },
        onChangeThemeMode: (mode: LuxThemeMode) => {
          this.themeMode = mode;
        }
      }) {
        if (this.inSettings) {
          LuxShowcaseSettingsHost({
            activeSettingsId: this.activeSettingsId,
            themeMode: this.themeMode,
            contrastMode: this.contrastMode,
            reducedMotion: this.reducedMotion,
            languageId: this.languageId,
            launchAtLogin: this.launchAtLogin,
            palette: this.currentPalette(),
            hairlineWidth: this.currentHairline(),
            onChangeThemeMode: (mode: LuxThemeMode) => {
              this.themeMode = mode;
            },
            onChangeContrastMode: (mode: LuxContrastMode) => {
              this.contrastMode = mode;
            },
            onChangeReducedMotion: (enabled: boolean) => {
              this.reducedMotion = enabled;
            },
            onChangeLanguage: (langId: string) => {
              this.languageId = langId;
            },
            onChangeLaunchAtLogin: (enabled: boolean) => {
              this.launchAtLogin = enabled;
            },
            onNotify: (msg: string) => {
              this.showToast(msg);
            }
          })
        } else if (this.activeNavId === 'slots') {
          LuxShowcaseSlotsGallery({
            palette: this.currentPalette(),
            hairlineWidth: this.currentHairline(),
            reducedMotion: this.reducedMotion,
            onNotify: (msg: string) => {
              this.showToast(msg);
            }
          })
        } else if (this.activeNavId === 'messages') {
          Column() {
            DualPaneMessagingSlot({
              compactSinglePane: this.formFactor === 'phone',
              palette: this.currentPalette(),
              hairlineWidth: this.currentHairline(),
              onSendMessage: (_threadId: string, _text: string) => {
                this.showToast('消息已发送');
              }
            })
          }
          .width('100%')
          .height('100%')
          .padding(LuxMetrics.space4)
        } else {
          this.renderComponentsGallery()
        }
      }

      LuxModal({
        visible: this.modalOpen,
        title: '高锐度实底弹窗',
        subtitle: '100% 不透明实底，绝不穿透底层文字。',
        palette: this.currentPalette(),
        hairlineWidth: this.currentHairline(),
        compactMobile: this.formFactor === 'phone',
        onCancel: () => {
          this.modalOpen = false;
        },
        onConfirm: () => {
          this.modalOpen = false;
          this.showToast('弹窗操作已确认');
        }
      }) {
        Text('HarmonyOS NEXT 3.5× DPR 光学防护与同心圆角验证。')
          .fontSize(LuxTypography.navItemSize)
          .fontFamily(LuxTypography.fontFamilySans)
          .fontColor(this.currentPalette().textSecondary)
      }

      LuxSheet({
        visible: this.sheetOpen,
        title: '原生抽屉 / 底部表单',
        placement: this.formFactor === 'phone' ? 'bottom' : 'right',
        palette: this.currentPalette(),
        hairlineWidth: this.currentHairline(),
        onDismiss: () => {
          this.sheetOpen = false;
        }
      }) {
        Text('手机形态自动呈现 20vp 圆角 Bottom Sheet，平板与 PC 2in1 自动呈现右侧抽屉。')
          .fontSize(LuxTypography.bodySize)
          .fontFamily(LuxTypography.fontFamilySans)
          .fontColor(this.currentPalette().textSecondary)
      }

      Column() {
        LuxToast({
          visible: this.toastVisible,
          message: this.toastMessage,
          tone: 'success',
          palette: this.currentPalette(),
          hairlineWidth: this.currentHairline(),
          onDismiss: () => {
            this.toastVisible = false;
          }
        })
      }
      .padding({ top: LuxMetrics.space4 })
      .hitTestBehavior(HitTestMode.Transparent)
    }
    .width('100%')
    .height('100%')
  }
}
