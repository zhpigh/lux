/**
 * LuxSettingsTypes.ets — Shared Data Contracts for the 7 Universal Settings Templates.
 *
 * Tabs: General / AiModels / McpCli / Permissions / OpLog / Advanced / About.
 * Zero hardcoded CJK strings: buildUniversalSettingsTabs() resolves all 30 locales
 * directly from generated/LuxStrings.ets (with Default and Compact length tiers).
 *
 * License: MIT OR Apache-2.0
 */

import { LuxStringTier } from '../generated/LuxStrings';
import { LuxNavItem } from '../shell/LuxShellTypes';
import { luxStr } from '../tokens/LuxLocale';

export type LuxSettingsTabId =
  | 'general'
  | 'aiModels'
  | 'mcpCli'
  | 'permissions'
  | 'opLog'
  | 'advanced'
  | 'about';

export function buildUniversalSettingsTabs(
  locale: string,
  compact: boolean = false
): LuxNavItem[] {
  const tier: LuxStringTier = compact ? LuxStringTier.Compact : LuxStringTier.Default;
  return [
    { id: 'general', label: luxStr(locale, 'settingsGeneral', tier), icon: 'settingsGeneral' },
    { id: 'aiModels', label: luxStr(locale, 'settingsAiModels', tier), icon: 'settingsAi' },
    { id: 'mcpCli', label: luxStr(locale, 'settingsMcpCli', tier), icon: 'settingsMcp' },
    { id: 'permissions', label: luxStr(locale, 'settingsPermissions', tier), icon: 'shield' },
    { id: 'opLog', label: luxStr(locale, 'settingsOpLog', tier), icon: 'settingsLogs' },
    { id: 'advanced', label: luxStr(locale, 'settingsAdvanced', tier), icon: 'settingsAdvanced' },
    { id: 'about', label: luxStr(locale, 'settingsAbout', tier), icon: 'settingsAbout' }
  ];
}

export const LUX_UNIVERSAL_SETTINGS_TABS: LuxNavItem[] = buildUniversalSettingsTabs('en', false);

export type LuxPermissionLevel =
  | 'deny_all'
  | 'read_only'
  | 'ask_approval'
  | 'full_access';

export interface LuxAiAccountEntry {
  readonly id: string;
  readonly providerName: string;
  readonly accountLabel: string;
  readonly summary: string;
  readonly remainingPercent: number;
  readonly resetHint: string;
  readonly enabled: boolean;
  readonly isLocal: boolean;
  readonly contextWindow: string;
}

export interface LuxSystemPermissionEntry {
  readonly id: string;
  readonly titleKey: string;
  readonly descKey: string;
  readonly title?: string;
  readonly description?: string;
  readonly granted: boolean;
  readonly requiresRestart?: boolean;
}

export interface LuxOpLogEntry {
  readonly id: string;
  readonly timestamp: string;
  readonly actorKind: 'human' | 'ai';
  readonly action: string;
  readonly target: string;
  readonly detail: string;
  readonly highRisk?: boolean;
  readonly failed?: boolean;
  readonly status: 'success' | 'warning' | 'danger' | 'muted';
}
