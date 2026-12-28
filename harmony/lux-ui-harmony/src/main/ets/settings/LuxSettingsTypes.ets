/**
 * LuxSettingsTypes.ets — Shared Data Contracts for the 7 Universal Settings Templates.
 *
 * Tabs: General / AiModels / McpCli / Permissions / OpLog / Advanced / About
 * Icons align with brand-and-iconography.md §7.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxNavItem } from '../shell/LuxShellTypes';

export type LuxSettingsTabId =
  | 'general'
  | 'aiModels'
  | 'mcpCli'
  | 'permissions'
  | 'opLog'
  | 'advanced'
  | 'about';

export const LUX_UNIVERSAL_SETTINGS_TABS: LuxNavItem[] = [
  { id: 'general', label: '通用', icon: 'general' },
  { id: 'aiModels', label: 'AI 与模型', icon: 'aiSpark' },
  { id: 'mcpCli', label: 'MCP 与 CLI', icon: 'terminal' },
  { id: 'permissions', label: '系统权限', icon: 'shield' },
  { id: 'opLog', label: '操作日志', icon: 'logs' },
  { id: 'advanced', label: '高级', icon: 'advanced' },
  { id: 'about', label: '关于', icon: 'about' }
];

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
  readonly title: string;
  readonly description: string;
  readonly granted: boolean;
  readonly requiresRestart?: boolean;
}

export interface LuxOpLogEntry {
  readonly id: string;
  readonly timestamp: string;
  readonly actor: string;
  readonly action: string;
  readonly target: string;
  readonly detail: string;
  readonly status: 'success' | 'warning' | 'danger' | 'muted';
}
