/**
 * LuxShellTypes.ets — Adaptive 4-Form-Factor Shell Contracts & Sidebar Math.
 *
 * Covers HarmonyOS NEXT Phone, Foldable, Tablet, and PC 2in1 form factors.
 * All breakpoints, sidebar drag limits, and theme segment labels derive from SSOT.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxIconName } from '../components/LuxIcon';
import { LuxSegmentOption } from '../components/LuxSegmentedControl';
import { luxStr } from '../tokens/LuxLocale';
import { LuxThemeMode } from '../tokens/LuxTheme';
import { LuxMetrics } from '../tokens/LuxTokens';

export type LuxFormFactor = 'phone' | 'foldable' | 'tablet' | 'pc2in1';

export interface LuxNavItem {
  readonly id: string;
  readonly label: string;
  readonly icon: LuxIconName;
  readonly badgeCount?: number;
}

export function resolveLuxFormFactor(viewportWidthVp: number): LuxFormFactor {
  if (viewportWidthVp < LuxMetrics.phoneMaxWidth) {
    return 'phone';
  }
  if (viewportWidthVp < LuxMetrics.foldableMaxWidth) {
    return 'foldable';
  }
  if (viewportWidthVp < LuxMetrics.tabletMaxWidth) {
    return 'tablet';
  }
  return 'pc2in1';
}

export function clampMainSidebarWidth(candidateWidth: number): number {
  if (candidateWidth < LuxMetrics.sidebarMinWidth) {
    return LuxMetrics.sidebarMinWidth;
  }
  if (candidateWidth > LuxMetrics.sidebarMaxWidth) {
    return LuxMetrics.sidebarMaxWidth;
  }
  return candidateWidth;
}

export function clampSettingsSidebarWidth(candidateWidth: number): number {
  if (candidateWidth < LuxMetrics.settingsSidebarMinWidth) {
    return LuxMetrics.settingsSidebarMinWidth;
  }
  if (candidateWidth > LuxMetrics.settingsSidebarMaxWidth) {
    return LuxMetrics.settingsSidebarMaxWidth;
  }
  return candidateWidth;
}

export function shouldAutoCollapseMainSidebar(rawDragWidth: number): boolean {
  return rawDragWidth < LuxMetrics.sidebarCollapseThreshold;
}

export function resolveThemeCycleIcon(mode: LuxThemeMode): LuxIconName {
  if (mode === 'light') {
    return 'themeLight';
  }
  if (mode === 'dark') {
    return 'themeDark';
  }
  return 'themeSystem';
}

export function buildLuxThemeSegments(locale: string): LuxSegmentOption[] {
  return [
    { id: 'system', label: '', icon: 'themeSystem', accessibilityLabel: luxStr(locale, 'themeSystem') },
    { id: 'light', label: '', icon: 'themeLight', accessibilityLabel: luxStr(locale, 'themeLight') },
    { id: 'dark', label: '', icon: 'themeDark', accessibilityLabel: luxStr(locale, 'themeDark') }
  ];
}

export const LUX_THEME_SEGMENTS: LuxSegmentOption[] = [
  { id: 'system', label: '', icon: 'themeSystem', accessibilityLabel: 'System' },
  { id: 'light', label: '', icon: 'themeLight', accessibilityLabel: 'Light' },
  { id: 'dark', label: '', icon: 'themeDark', accessibilityLabel: 'Dark' }
];
