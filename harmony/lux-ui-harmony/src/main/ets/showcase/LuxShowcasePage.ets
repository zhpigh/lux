/**
 * LuxShowcasePage.ets — Deterministic 3-Form x 6-State HarmonyOS NEXT Showcase & Capture Harness.
 *
 * Ready for win-test 3-HVD (Pura 90 / MatePad Pro / MateBook Pro) hdc snapshot_display capture:
 * - Form factors: pc2in1 | tablet | phone (via launch params / AppStorage or UI toggle)
 * - 6 Gate-6 states: dark-zh | light-zh | dark-en | light-en | dark-ar-rtl | settings-dark
 * - Live 30-locale switching + Direction.Rtl full-window mirroring + PC titlebar chrome sync.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxCommandItem, LuxCommandPalette } from '../components/LuxCommandPalette';
import { LuxModal } from '../components/LuxModal';
import { LuxSheet } from '../components/LuxSheet';
import { LuxToast } from '../components/LuxToast';
import { buildUniversalSettingsTabs, LuxSettingsTabId } from '../settings/LuxSettingsTypes';
import { syncLuxHarmonyWindowChrome } from '../shell/LuxHarmonyWindowChrome';
import { LuxShell } from '../shell/LuxShell';
import { LuxFormFactor, LuxNavItem } from '../shell/LuxShellTypes';
import { DualPaneMessagingSlot } from '../slots/DualPaneMessagingSlot';
import { luxUiText } from '../tokens/LuxHarmonyI18n';
import { LUX_IS_RTL_KEY, LUX_LOCALE_CODE_KEY, LuxLocaleController, luxStr } from '../tokens/LuxLocale';
import {
  LUX_CONTRAST_MODE_KEY,
  LUX_SYSTEM_DARK_KEY,
  LUX_THEME_MODE_KEY,
  LuxContrastMode,
  LuxThemeMode,
  resolveLuxAppearance,
  resolveLuxHairlineWidth,
  resolveLuxPalette
} from '../tokens/LuxTheme';
import { LuxColorPalette, LuxMetrics, LuxTypography } from '../tokens/LuxTokens';
import { LuxCaptureState, LuxShowcaseComponentsGallery } from './LuxShowcaseGallery';
import {
  LUX_CAPTURE_FORM_FACTOR_KEY,
  LUX_CAPTURE_PHONE_DETAIL_KEY,
  LUX_CAPTURE_SETTINGS_TAB_KEY,
  LUX_CAPTURE_STATE_KEY,
  LuxShowcaseSettingsHost,
  LuxShowcaseSlotsGallery
} from './LuxShowcaseSections';

@Component
export struct LuxShowcasePage {
  @State private themeMode: LuxThemeMode = 'dark';
  @State private contrastMode: LuxContrastMode = 'standard';
  @State private reducedMotion: boolean = false;
  @State private languageId: string = 'zh-Hans';
  @State private launchAtLogin: boolean = true;
  @State private silentLaunchToTray: boolean = true;

  @State private formFactor: LuxFormFactor = 'pc2in1';
  @State private captureState: LuxCaptureState = 'dark-zh';
  @State private activeNavId: string = 'components';
  @State private inSettings: boolean = false;
  @State private activeSettingsId: LuxSettingsTabId = 'general';
  @State private phoneSettingsShowingDetail: boolean = false;

  @State private modalOpen: boolean = false;
  @State private sheetOpen: boolean = false;
  @State private cmdkOpen: boolean = false;
  @State private toastVisible: boolean = false;
  @State private toastMessage: string = '';

  @StorageProp(LUX_CAPTURE_FORM_FACTOR_KEY) @Watch('onLaunchParamsChanged') private launchFormFactor: string = '';
  @StorageProp(LUX_CAPTURE_STATE_KEY) @Watch('onLaunchParamsChanged') private launchState: string = '';
  @StorageProp(LUX_CAPTURE_SETTINGS_TAB_KEY) @Watch('onLaunchParamsChanged') private launchSettingsTab: string = '';
  @StorageProp(LUX_CAPTURE_PHONE_DETAIL_KEY) @Watch('onLaunchParamsChanged') private launchPhoneDetail: boolean = false;

  private localeController: LuxLocaleController = new LuxLocaleController('zh-Hans');

  aboutToAppear(): void {
    this.syncLocaleStorage(this.languageId);
    this.applyLaunchOverrides();
    this.syncWindowChrome();
  }

  private onLaunchParamsChanged(): void {
    this.applyLaunchOverrides();
  }

  private applyLaunchOverrides(): void {
    if (
      this.launchFormFactor === 'phone' ||
      this.launchFormFactor === 'tablet' ||
      this.launchFormFactor === 'pc2in1' ||
      this.launchFormFactor === 'foldable'
    ) {
      this.formFactor = this.launchFormFactor as LuxFormFactor;
    }
    if (
      this.launchState === 'dark-zh' ||
      this.launchState === 'light-zh' ||
      this.launchState === 'dark-en' ||
      this.launchState === 'light-en' ||
      this.launchState === 'dark-ar-rtl' ||
      this.launchState === 'settings-dark'
    ) {
      this.applyCaptureState(this.launchState as LuxCaptureState);
    }
    if (this.launchSettingsTab.length > 0) {
      this.activeSettingsId = this.launchSettingsTab as LuxSettingsTabId;
    }
    if (this.launchPhoneDetail) {
      this.phoneSettingsShowingDetail = true;
    }
    this.syncWindowChrome();
  }

  private syncLocaleStorage(code: string): void {
    const snap = this.localeController.setLocale(code);
    this.languageId = snap.requestedCode;
    AppStorage.setOrCreate<string>(LUX_LOCALE_CODE_KEY, snap.requestedCode);
    AppStorage.setOrCreate<boolean>(LUX_IS_RTL_KEY, snap.isRtl);
  }

  private syncWindowChrome(): void {
    AppStorage.setOrCreate<LuxThemeMode>(LUX_THEME_MODE_KEY, this.themeMode);
    AppStorage.setOrCreate<boolean>(LUX_SYSTEM_DARK_KEY, true);
    AppStorage.setOrCreate<LuxContrastMode>(LUX_CONTRAST_MODE_KEY, this.contrastMode);
    const appearance = resolveLuxAppearance(this.themeMode, true);
    syncLuxHarmonyWindowChrome(
      getContext(this),
      appearance,
      this.currentPalette(),
      this.formFactor === 'pc2in1'
    );
  }

  private applyCaptureState(state: LuxCaptureState): void {
    this.captureState = state;
    this.modalOpen = false;
    this.sheetOpen = false;
    this.cmdkOpen = false;
    this.themeMode = (state === 'light-zh' || state === 'light-en') ? 'light' : 'dark';
    const nextLocale: string = state === 'dark-ar-rtl'
      ? 'ar'
      : ((state === 'dark-en' || state === 'light-en') ? 'en' : 'zh-Hans');
    this.syncLocaleStorage(nextLocale);
    this.inSettings = state === 'settings-dark';
    this.activeNavId = 'components';
    if (this.inSettings) {
      this.activeSettingsId = 'general';
      this.phoneSettingsShowingDetail = false;
    }
    this.syncWindowChrome();
  }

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

  private showcaseNavItems(): LuxNavItem[] {
    return [
      { id: 'components', label: luxUiText(this.languageId, 'navComponents'), icon: 'home' },
      { id: 'slots', label: luxUiText(this.languageId, 'navSlots'), icon: 'radar' },
      { id: 'messages', label: luxUiText(this.languageId, 'navMessages'), icon: 'message' }
    ];
  }

  private commandItems(): LuxCommandItem[] {
    return [
      { id: 'state:dark-zh', label: 'dark-zh', subtitle: luxStr(this.languageId, 'themeDark'), icon: 'themeDark' },
      { id: 'state:light-zh', label: 'light-zh', subtitle: luxStr(this.languageId, 'themeLight'), icon: 'themeLight' },
      { id: 'state:dark-en', label: 'dark-en', subtitle: 'English · Dark', icon: 'translate' },
      { id: 'state:dark-ar-rtl', label: 'dark-ar-rtl', subtitle: 'العربية · RTL', icon: 'translate' },
      { id: 'state:settings-dark', label: luxStr(this.languageId, 'settings'), subtitle: luxStr(this.languageId, 'settingsGeneral'), icon: 'settings', shortcut: 'Ctrl+,' }
    ];
  }

  private phoneTopTitle(): string {
    if (this.inSettings && this.phoneSettingsShowingDetail) {
      const tabs: LuxNavItem[] = buildUniversalSettingsTabs(this.languageId, false);
      for (let i = 0; i < tabs.length; i++) {
        if (tabs[i].id === this.activeSettingsId) {
          return tabs[i].label;
        }
      }
      return luxStr(this.languageId, 'settings');
    }
    return this.activeNavId === 'slots'
      ? luxUiText(this.languageId, 'navSlots')
      : (this.activeNavId === 'messages' ? luxUiText(this.languageId, 'navMessages') : 'jvs');
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      LuxShell({
        brandName: 'jvs',
        navItems: this.showcaseNavItems(),
        activeNavId: this.activeNavId,
        settingsItems: buildUniversalSettingsTabs(this.languageId, false),
        activeSettingsId: this.activeSettingsId,
        inSettings: this.inSettings,
        phoneSettingsShowingDetail: this.phoneSettingsShowingDetail,
        phoneTopTitle: this.phoneTopTitle(),
        phoneBackLabel: luxStr(this.languageId, 'settings'),
        themeMode: this.themeMode,
        locale: this.languageId,
        palette: this.currentPalette(),
        hairlineWidth: this.currentHairline(),
        reducedMotion: this.reducedMotion,
        formFactorOverride: this.formFactor,
        hidePhoneBottomBar: this.modalOpen || this.sheetOpen || this.cmdkOpen,
        onSelectNav: (id: string) => { this.activeNavId = id; },
        onSelectSettings: (id: string) => { this.activeSettingsId = id as LuxSettingsTabId; },
        onOpenSettings: () => { this.inSettings = true; this.phoneSettingsShowingDetail = false; },
        onCloseSettings: () => { this.inSettings = false; this.phoneSettingsShowingDetail = false; },
        onPhoneBack: () => {
          if (this.phoneSettingsShowingDetail) {
            this.phoneSettingsShowingDetail = false;
          } else {
            this.inSettings = false;
          }
        },
        onOpenFeedback: () => {
          this.inSettings = true;
          this.activeSettingsId = 'about';
          this.phoneSettingsShowingDetail = true;
        },
        onOpenCommandPalette: () => { this.cmdkOpen = true; },
        onChangeThemeMode: (mode: LuxThemeMode) => { this.themeMode = mode; this.syncWindowChrome(); }
      }) {
        if (this.inSettings) {
          LuxShowcaseSettingsHost({
            activeSettingsId: this.activeSettingsId,
            themeMode: this.themeMode,
            contrastMode: this.contrastMode,
            reducedMotion: this.reducedMotion,
            languageId: this.languageId,
            launchAtLogin: this.launchAtLogin,
            silentLaunchToTray: this.silentLaunchToTray,
            isPhone: this.formFactor === 'phone',
            phoneShowingDetail: this.phoneSettingsShowingDetail,
            palette: this.currentPalette(),
            hairlineWidth: this.currentHairline(),
            onChangeThemeMode: (mode: LuxThemeMode) => { this.themeMode = mode; this.syncWindowChrome(); },
            onChangeContrastMode: (mode: LuxContrastMode) => { this.contrastMode = mode; this.syncWindowChrome(); },
            onChangeReducedMotion: (enabled: boolean) => { this.reducedMotion = enabled; },
            onChangeLanguage: (langId: string) => { this.syncLocaleStorage(langId); },
            onChangeLaunchAtLogin: (enabled: boolean) => { this.launchAtLogin = enabled; },
            onChangeSilentLaunch: (enabled: boolean) => { this.silentLaunchToTray = enabled; },
            onSelectPhoneTab: (tabId: LuxSettingsTabId) => {
              this.activeSettingsId = tabId;
              this.phoneSettingsShowingDetail = true;
            },
            onCloseSettings: () => { this.inSettings = false; this.phoneSettingsShowingDetail = false; },
            onOpenFeedback: () => { this.activeSettingsId = 'about'; this.phoneSettingsShowingDetail = true; },
            onNotify: (msg: string) => { this.showToast(msg); }
          })
        } else if (this.activeNavId === 'slots') {
          LuxShowcaseSlotsGallery({
            locale: this.languageId,
            isPhone: this.formFactor === 'phone',
            palette: this.currentPalette(),
            hairlineWidth: this.currentHairline(),
            reducedMotion: this.reducedMotion,
            onNotify: (msg: string) => { this.showToast(msg); }
          })
        } else if (this.activeNavId === 'messages') {
          Column() {
            DualPaneMessagingSlot({
              compactSinglePane: this.formFactor === 'phone',
              locale: this.languageId,
              palette: this.currentPalette(),
              hairlineWidth: this.currentHairline(),
              onSendMessage: () => { this.showToast(luxStr(this.languageId, 'done')); }
            })
          }
          .width('100%')
          .height('100%')
          .padding(this.formFactor === 'phone' ? LuxMetrics.space2 : LuxMetrics.space4)
        } else {
          LuxShowcaseComponentsGallery({
            locale: this.languageId,
            formFactor: this.formFactor,
            captureState: this.captureState,
            palette: this.currentPalette(),
            hairlineWidth: this.currentHairline(),
            reducedMotion: this.reducedMotion,
            onChangeFormFactor: (ff: LuxFormFactor) => { this.formFactor = ff; this.syncWindowChrome(); },
            onApplyCaptureState: (state: LuxCaptureState) => { this.applyCaptureState(state); },
            onOpenModal: () => { this.modalOpen = true; },
            onOpenSheet: () => { this.sheetOpen = true; },
            onOpenCmdk: () => { this.cmdkOpen = true; },
            onNotify: (msg: string) => { this.showToast(msg); }
          })
        }
      }

      LuxModal({
        visible: this.modalOpen,
        title: luxUiText(this.languageId, 'modalFormTitle'),
        subtitle: luxUiText(this.languageId, 'modalFormSubtitle'),
        palette: this.currentPalette(),
        hairlineWidth: this.currentHairline(),
        compactMobile: this.formFactor === 'phone',
        formSheet: this.formFactor !== 'phone',
        onCancel: () => { this.modalOpen = false; },
        onConfirm: () => { this.modalOpen = false; this.showToast(luxStr(this.languageId, 'done')); }
      }) {
        Text(luxUiText(this.languageId, 'modalFormBody'))
          .fontSize(LuxTypography.navItemSize)
          .fontFamily(LuxTypography.fontFamilySans)
          .fontColor(this.currentPalette().textSecondary)
      }

      LuxSheet({
        visible: this.sheetOpen,
        title: luxUiText(this.languageId, 'sheetAdaptiveTitle'),
        placement: this.formFactor === 'phone' ? 'bottom' : 'right',
        palette: this.currentPalette(),
        hairlineWidth: this.currentHairline(),
        onDismiss: () => { this.sheetOpen = false; }
      }) {
        Text(luxUiText(this.languageId, 'sheetAdaptiveBody'))
          .fontSize(LuxTypography.bodySize)
          .fontFamily(LuxTypography.fontFamilySans)
          .fontColor(this.currentPalette().textSecondary)
      }

      LuxCommandPalette({
        visible: this.cmdkOpen,
        items: this.commandItems(),
        locale: this.languageId,
        palette: this.currentPalette(),
        hairlineWidth: this.currentHairline(),
        onSelect: (id: string) => {
          if (id.startsWith('state:')) {
            this.applyCaptureState(id.substring(6) as LuxCaptureState);
          }
        },
        onDismiss: () => { this.cmdkOpen = false; }
      })

      Column() {
        LuxToast({
          visible: this.toastVisible,
          message: this.toastMessage,
          tone: 'success',
          palette: this.currentPalette(),
          hairlineWidth: this.currentHairline(),
          onDismiss: () => { this.toastVisible = false; }
        })
      }
      .padding({ top: LuxMetrics.space4 })
      .hitTestBehavior(HitTestMode.Transparent)
    }
    .width('100%')
    .height('100%')
  }
}
