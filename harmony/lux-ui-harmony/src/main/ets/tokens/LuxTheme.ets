/**
 * LuxTheme.ets — Reactive 5-Palette Theme Engine for HarmonyOS NEXT.
 *
 * Supports standard Dark/Light, High-Contrast Dark/Light (WCAG AAA >= 14:1),
 * and OLED Watch surface profiles derived exclusively from generated LuxTokens.
 *
 * License: MIT OR Apache-2.0
 */

import {
  LUX_DARK_PALETTE,
  LUX_HIGH_CONTRAST_DARK_PALETTE,
  LUX_HIGH_CONTRAST_LIGHT_PALETTE,
  LUX_LIGHT_PALETTE,
  LUX_OLED_WATCH_PALETTE,
  LuxColorPalette,
  LuxHarmonyOptics,
  LuxMetrics
} from './LuxTokens';

export type LuxThemeMode = 'system' | 'light' | 'dark';
export type LuxResolvedAppearance = 'light' | 'dark';
export type LuxContrastMode = 'standard' | 'high';
export type LuxSurfaceProfile = 'standard' | 'oledBlack' | 'livingRoomDark';

export const LUX_THEME_MODE_KEY: string = 'lux.theme.mode';
export const LUX_SYSTEM_DARK_KEY: string = 'lux.theme.systemDark';
export const LUX_CONTRAST_MODE_KEY: string = 'lux.theme.contrast';
export const LUX_REDUCED_MOTION_KEY: string = 'lux.motion.reduced';
export const LUX_SURFACE_PROFILE_KEY: string = 'lux.theme.surfaceProfile';

export interface LuxThemeSnapshot {
  readonly mode: LuxThemeMode;
  readonly resolved: LuxResolvedAppearance;
  readonly contrast: LuxContrastMode;
  readonly reducedMotion: boolean;
  readonly surfaceProfile: LuxSurfaceProfile;
  readonly palette: LuxColorPalette;
  readonly hairlineWidth: number;
}

export function resolveLuxAppearance(
  mode: LuxThemeMode,
  systemIsDark: boolean
): LuxResolvedAppearance {
  if (mode === 'dark') {
    return 'dark';
  }
  if (mode === 'light') {
    return 'light';
  }
  return systemIsDark ? 'dark' : 'light';
}

export function resolveLuxPalette(
  mode: LuxThemeMode,
  systemIsDark: boolean,
  contrast: LuxContrastMode = 'standard',
  surfaceProfile: LuxSurfaceProfile = 'standard'
): LuxColorPalette {
  if (surfaceProfile === 'oledBlack') {
    return LUX_OLED_WATCH_PALETTE;
  }
  const appearance: LuxResolvedAppearance = resolveLuxAppearance(mode, systemIsDark);
  if (contrast === 'high') {
    return appearance === 'dark'
      ? LUX_HIGH_CONTRAST_DARK_PALETTE
      : LUX_HIGH_CONTRAST_LIGHT_PALETTE;
  }
  return appearance === 'dark' ? LUX_DARK_PALETTE : LUX_LIGHT_PALETTE;
}

export function resolveLuxHairlineWidth(
  contrast: LuxContrastMode,
  surfaceProfile: LuxSurfaceProfile = 'standard'
): number {
  if (contrast === 'high') {
    return LuxMetrics.highContrastBorderWidth;
  }
  if (surfaceProfile === 'livingRoomDark') {
    return 1.0;
  }
  return LuxHarmonyOptics.hairlineVp;
}

export function createLuxThemeSnapshot(
  mode: LuxThemeMode = 'system',
  systemIsDark: boolean = true,
  contrast: LuxContrastMode = 'standard',
  reducedMotion: boolean = false,
  surfaceProfile: LuxSurfaceProfile = 'standard'
): LuxThemeSnapshot {
  return {
    mode: mode,
    resolved: resolveLuxAppearance(mode, systemIsDark),
    contrast: contrast,
    reducedMotion: reducedMotion,
    surfaceProfile: surfaceProfile,
    palette: resolveLuxPalette(mode, systemIsDark, contrast, surfaceProfile),
    hairlineWidth: resolveLuxHairlineWidth(contrast, surfaceProfile)
  };
}

export function cycleLuxThemeMode(current: LuxThemeMode): LuxThemeMode {
  if (current === 'system') {
    return 'light';
  }
  if (current === 'light') {
    return 'dark';
  }
  return 'system';
}

export class LuxThemeController {
  private mode: LuxThemeMode = 'system';
  private systemIsDark: boolean = true;
  private contrast: LuxContrastMode = 'standard';
  private reducedMotion: boolean = false;
  private surfaceProfile: LuxSurfaceProfile = 'standard';

  constructor(
    initialMode: LuxThemeMode = 'system',
    systemIsDark: boolean = true,
    contrast: LuxContrastMode = 'standard',
    reducedMotion: boolean = false,
    surfaceProfile: LuxSurfaceProfile = 'standard'
  ) {
    this.mode = initialMode;
    this.systemIsDark = systemIsDark;
    this.contrast = contrast;
    this.reducedMotion = reducedMotion;
    this.surfaceProfile = surfaceProfile;
    this.syncAppStorage();
  }

  public getSnapshot(): LuxThemeSnapshot {
    return createLuxThemeSnapshot(
      this.mode,
      this.systemIsDark,
      this.contrast,
      this.reducedMotion,
      this.surfaceProfile
    );
  }

  public setThemeMode(mode: LuxThemeMode): LuxThemeSnapshot {
    this.mode = mode;
    this.syncAppStorage();
    return this.getSnapshot();
  }

  public cycleMode(): LuxThemeSnapshot {
    return this.setThemeMode(cycleLuxThemeMode(this.mode));
  }

  public setSystemColorModeIsDark(isDark: boolean): LuxThemeSnapshot {
    this.systemIsDark = isDark;
    this.syncAppStorage();
    return this.getSnapshot();
  }

  public setContrastMode(contrast: LuxContrastMode): LuxThemeSnapshot {
    this.contrast = contrast;
    this.syncAppStorage();
    return this.getSnapshot();
  }

  public setReducedMotion(enabled: boolean): LuxThemeSnapshot {
    this.reducedMotion = enabled;
    this.syncAppStorage();
    return this.getSnapshot();
  }

  public setSurfaceProfile(profile: LuxSurfaceProfile): LuxThemeSnapshot {
    this.surfaceProfile = profile;
    this.syncAppStorage();
    return this.getSnapshot();
  }

  private syncAppStorage(): void {
    AppStorage.setOrCreate<LuxThemeMode>(LUX_THEME_MODE_KEY, this.mode);
    AppStorage.setOrCreate<boolean>(LUX_SYSTEM_DARK_KEY, this.systemIsDark);
    AppStorage.setOrCreate<LuxContrastMode>(LUX_CONTRAST_MODE_KEY, this.contrast);
    AppStorage.setOrCreate<boolean>(LUX_REDUCED_MOTION_KEY, this.reducedMotion);
    AppStorage.setOrCreate<LuxSurfaceProfile>(LUX_SURFACE_PROFILE_KEY, this.surfaceProfile);
  }
}
