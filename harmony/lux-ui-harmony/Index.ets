/**
 * Index.ets — Root HAR Barrel Export for @lux-ui/harmony.
 *
 * Dual-licensed MIT OR Apache-2.0. Pure native HarmonyOS NEXT ArkTS + ArkUI.
 */

// Layer 0: Tokens & Theme
export {
  LuxColorPalette,
  LUX_DARK_PALETTE,
  LUX_LIGHT_PALETTE,
  LUX_HIGH_CONTRAST_DARK_PALETTE,
  LUX_HIGH_CONTRAST_LIGHT_PALETTE,
  LuxHarmonyOptics,
  LuxMetrics,
  LuxTypography,
  LuxIconMetrics,
  LuxMotion,
  LuxZIndex
} from './src/main/ets/tokens/LuxTokens';

export {
  LuxThemeMode,
  LuxResolvedAppearance,
  LuxContrastMode,
  LuxThemeSnapshot,
  LUX_THEME_MODE_KEY,
  LUX_SYSTEM_DARK_KEY,
  LUX_CONTRAST_MODE_KEY,
  LUX_REDUCED_MOTION_KEY,
  resolveLuxAppearance,
  resolveLuxPalette,
  resolveLuxHairlineWidth,
  createLuxThemeSnapshot,
  cycleLuxThemeMode,
  LuxThemeController
} from './src/main/ets/tokens/LuxTheme';

// Adaptive 4-Form-Factor Shell
export {
  LuxFormFactor,
  LuxNavItem,
  LUX_THEME_SEGMENTS,
  resolveLuxFormFactor,
  clampMainSidebarWidth,
  clampSettingsSidebarWidth,
  shouldAutoCollapseMainSidebar,
  resolveThemeCycleIcon
} from './src/main/ets/shell/LuxShellTypes';
export { LuxShell } from './src/main/ets/shell/LuxShell';

// 14 Core ArkUI Components
export { LuxCard } from './src/main/ets/components/LuxCard';
export { LuxSegmentedControl, LuxSegmentOption } from './src/main/ets/components/LuxSegmentedControl';
export { LuxButton, LuxButtonVariant, LuxButtonSize } from './src/main/ets/components/LuxButton';
export { LuxSwitch, LuxSwitchSize } from './src/main/ets/components/LuxSwitch';
export { LuxPopMenu, LuxPopMenuItem } from './src/main/ets/components/LuxPopMenu';
export { LuxModal } from './src/main/ets/components/LuxModal';
export { LuxSheet, LuxSheetPlacement } from './src/main/ets/components/LuxSheet';
export { LuxTextInput } from './src/main/ets/components/LuxTextInput';
export { LuxStatusDot, LuxStatusTone } from './src/main/ets/components/LuxStatusDot';
export { LuxToast } from './src/main/ets/components/LuxToast';
export { LuxIcon, LuxIconName, resolveIconStrokeWidth } from './src/main/ets/components/LuxIcon';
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

// 7 Universal Settings Templates
export {
  LuxSettingsTabId,
  LUX_UNIVERSAL_SETTINGS_TABS,
  LuxPermissionLevel,
  LuxAiAccountEntry,
  LuxSystemPermissionEntry,
  LuxOpLogEntry
} from './src/main/ets/settings/LuxSettingsTypes';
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

// Showcase
export { LuxShowcasePage } from './src/main/ets/showcase/LuxShowcasePage';
