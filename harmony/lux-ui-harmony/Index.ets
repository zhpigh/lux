/**
 * Index.ets — Root HAR Barrel Export for @lux-ui/harmony (v2.0.0).
 *
 * Dual-licensed MIT OR Apache-2.0. Pure native HarmonyOS NEXT ArkTS + ArkUI.
 */

// Layer 0: Generated Single-Source SSOT, Tokens, Theme & 30-Locale Engine
export {
  LuxColorPalette,
  LUX_DARK_PALETTE,
  LUX_LIGHT_PALETTE,
  LUX_HIGH_CONTRAST_DARK_PALETTE,
  LUX_HIGH_CONTRAST_LIGHT_PALETTE,
  LUX_OLED_WATCH_PALETTE,
  LUX_TOKENS_VERSION,
  LuxTokens,
  LuxFormFactorMetrics,
  LuxHarmonyOptics,
  LuxMetrics,
  LuxTypography,
  LuxIconMetrics,
  LuxMotion,
  LuxZIndex,
  clampCornerRadius
} from './src/main/ets/tokens/LuxTokens';

export {
  LuxThemeMode,
  LuxResolvedAppearance,
  LuxContrastMode,
  LuxSurfaceProfile,
  LuxThemeSnapshot,
  LUX_THEME_MODE_KEY,
  LUX_SYSTEM_DARK_KEY,
  LUX_CONTRAST_MODE_KEY,
  LUX_REDUCED_MOTION_KEY,
  LUX_SURFACE_PROFILE_KEY,
  resolveLuxAppearance,
  resolveLuxPalette,
  resolveLuxHairlineWidth,
  createLuxThemeSnapshot,
  cycleLuxThemeMode,
  LuxThemeController
} from './src/main/ets/tokens/LuxTheme';

export {
  LuxLocaleCatalog,
  LuxLocaleDirection,
  LuxLocaleInfo,
  LuxStrings,
  LuxStringTier,
  LuxLocaleSnapshot,
  LuxLocaleController,
  LUX_LOCALE_CODE_KEY,
  LUX_SYSTEM_LOCALE_KEY,
  LUX_IS_RTL_KEY,
  resolveEffectiveLocale,
  isLuxLocaleRtl,
  resolveLuxDirection,
  luxBidiIsolateLtr,
  luxStr,
  resolveLocaleNativeLabel,
  createLuxLocaleSnapshot
} from './src/main/ets/tokens/LuxLocale';

export { LuxIconCatalog, LuxVectorIcon, LuxVectorPath } from './src/main/ets/generated/LuxIconCatalog';

// Adaptive 3-Device Shell & PC Window Chrome
export {
  LuxFormFactor,
  LuxNavItem,
  LUX_THEME_SEGMENTS,
  buildLuxThemeSegments,
  resolveLuxFormFactor,
  clampMainSidebarWidth,
  clampSettingsSidebarWidth,
  shouldAutoCollapseMainSidebar,
  resolveThemeCycleIcon
} from './src/main/ets/shell/LuxShellTypes';
export { LuxShell } from './src/main/ets/shell/LuxShell';
export {
  LuxPointerCursorHelper,
  syncLuxHarmonyWindowChrome,
  startLuxWindowDrag,
  minimizeLuxWindow,
  toggleMaximizeLuxWindow,
  closeLuxWindow,
  LuxPcTitlebar
} from './src/main/ets/shell/LuxHarmonyWindowChrome';

// Core & High-Frequency v2 ArkUI Components
export { LuxCard } from './src/main/ets/components/LuxCard';
export { LuxSegmentedControl, LuxSegmentOption } from './src/main/ets/components/LuxSegmentedControl';
export { LuxButton, LuxButtonVariant, LuxButtonSize } from './src/main/ets/components/LuxButton';
export { LuxSwitch, LuxSwitchSize, LuxSwitchTone } from './src/main/ets/components/LuxSwitch';
export { LuxPopMenu, LuxPopMenuItem, LuxAdaptiveMenu } from './src/main/ets/components/LuxPopMenu';
export { LuxModal } from './src/main/ets/components/LuxModal';
export { LuxSheet, LuxSheetPlacement } from './src/main/ets/components/LuxSheet';
export { LuxTextInput } from './src/main/ets/components/LuxTextInput';
export { LuxStatusDot, LuxStatusTone } from './src/main/ets/components/LuxStatusDot';
export { LuxToast } from './src/main/ets/components/LuxToast';
export {
  LuxIcon,
  LuxIconName,
  resolveIconStrokeWidth,
  resolveCatalogIconKey,
  resolveLuxVectorIcon
} from './src/main/ets/components/LuxIcon';
export {
  LuxBrandMotion,
  LuxOrbState,
  LUX_JVS_BODY_PATH,
  LUX_JVS_MANE_PATH
} from './src/main/ets/components/LuxBrandMotion';
export {
  LuxProgressBar,
  LuxQuotaRing,
  resolveQuotaColor
} from './src/main/ets/components/LuxProgressBar';
export { LuxListRow, LuxBackButton } from './src/main/ets/components/LuxListRow';
export { LuxBadge, LuxKeycap } from './src/main/ets/components/LuxBadge';
export { LuxSlider, LuxSliderStop } from './src/main/ets/components/LuxSlider';
export { LuxTable, LuxTableColumn, LuxTableRow } from './src/main/ets/components/LuxTable';
export { LuxFilterBar, LuxFilterOption } from './src/main/ets/components/LuxFilterBar';
export { LuxAvatar } from './src/main/ets/components/LuxAvatar';
export { LuxQrCode } from './src/main/ets/components/LuxQrCode';
export { LuxMarkdownView } from './src/main/ets/components/LuxMarkdownView';
export { LuxMasterDetailSplit } from './src/main/ets/components/LuxMasterDetailSplit';
export { LuxCommandPalette, LuxCommandItem } from './src/main/ets/components/LuxCommandPalette';

// 7 Universal Settings Templates + Phone Inset Grouped Settings Root
export {
  LuxSettingsTabId,
  LUX_UNIVERSAL_SETTINGS_TABS,
  buildUniversalSettingsTabs,
  LuxPermissionLevel,
  LuxAiAccountEntry,
  LuxSystemPermissionEntry,
  LuxOpLogEntry
} from './src/main/ets/settings/LuxSettingsTypes';
export { LuxPhoneSettingsListPage } from './src/main/ets/settings/LuxPhoneSettingsListPage';
export { GeneralSettingsPage } from './src/main/ets/settings/GeneralSettingsPage';
export { AiModelsSettingsPage } from './src/main/ets/settings/AiModelsSettingsPage';
export { McpCliSettingsPage } from './src/main/ets/settings/McpCliSettingsPage';
export { PermissionsSettingsPage } from './src/main/ets/settings/PermissionsSettingsPage';
export { OpLogSettingsPage } from './src/main/ets/settings/OpLogSettingsPage';
export { AdvancedSettingsPage } from './src/main/ets/settings/AdvancedSettingsPage';
export { AboutSettingsPage } from './src/main/ets/settings/AboutSettingsPage';

// 7 HarmonyOS Native Capability Slots
export {
  LuxLiveViewMode,
  LuxDiscoveredDevice,
  LuxShortcutBinding,
  LuxMessageThread,
  LuxMessageItem
} from './src/main/ets/slots/LuxSlotTypes';
export { HardwareVideoSlot } from './src/main/ets/slots/HardwareVideoSlot';
export { LiveViewControlSlot } from './src/main/ets/slots/LiveViewControlSlot';
export { ScanKitSlot } from './src/main/ets/slots/ScanKitSlot';
export {
  PcKeyboardShortcutSlot,
  LuxKeyboardDelegate,
  DEFAULT_PC_SHORTCUTS
} from './src/main/ets/slots/PcKeyboardShortcutSlot';
export { TriLayerAiAuraSlot } from './src/main/ets/slots/TriLayerAiAuraSlot';
export { SparklineTelemetrySlot } from './src/main/ets/slots/SparklineTelemetrySlot';
export { DualPaneMessagingSlot } from './src/main/ets/slots/DualPaneMessagingSlot';

// Deterministic 3-Form x 6-State Showcase & Capture Harness
export { LuxShowcasePage } from './src/main/ets/showcase/LuxShowcasePage';
export { LuxCaptureState } from './src/main/ets/showcase/LuxShowcaseGallery';
export {
  LUX_CAPTURE_FORM_FACTOR_KEY,
  LUX_CAPTURE_STATE_KEY,
  LUX_CAPTURE_SETTINGS_TAB_KEY,
  LUX_CAPTURE_PHONE_DETAIL_KEY,
  LuxCaptureLaunchConfig,
  applyLuxCaptureLaunchConfig,
  applyLuxCaptureWantParameters
} from './src/main/ets/showcase/LuxShowcaseSections';
