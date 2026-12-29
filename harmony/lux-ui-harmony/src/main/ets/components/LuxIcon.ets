/**
 * LuxIcon.ets — Unified 195-Icon SVG Vector Renderer for ArkUI (HarmonyOS NEXT).
 *
 * Wired directly to generated/LuxIconCatalog.ets (8 Spirit Brands, 100+ UI Icons,
 * 31 3rd-Party Monochrome Brands, 43 Multi-Color Vector Country Flags).
 * - Preserves 3.5x DPR px viewBox scaling via LuxShapeGeometry.
 * - Applies explicit RTL horizontal flip (.scale({ x: -1, y: 1 })) ONLY when
 *   icon.mirrorInRtl === true and RTL layout is active.
 * - Supports per-path fill colors & opacities for all 43 vector flags and 2-tone spirits.
 * - Frames 24x16 country flags with 2vp rounded clip + 0.5vp hairline border so white
 *   flag fields (JP, SG, KR, IL, etc.) remain razor-sharp on #FFFFFF light cards.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxIconCatalog, LuxVectorIcon, LuxVectorPath } from '../generated/LuxIconCatalog';
import { LUX_IS_RTL_KEY } from '../tokens/LuxLocale';
import {
  LUX_CONTRAST_MODE_KEY,
  LUX_SYSTEM_DARK_KEY,
  LUX_THEME_MODE_KEY,
  LuxContrastMode,
  LuxThemeMode,
  resolveLuxPalette
} from '../tokens/LuxTheme';
import { LuxIconMetrics, LuxMetrics } from '../tokens/LuxTokens';
import {
  buildLuxShapeViewPort,
  buildLuxShapeViewPortRect,
  LuxShapeViewPort,
  LuxViewBoxRect,
  parseLuxViewBox,
  toLuxViewBoxPx
} from './LuxShapeGeometry';

export type LuxIconName = string;

const LEGACY_ICON_ALIASES: Map<string, string> = new Map<string, string>([
  ['sidebarToggle', 'sidebarCollapse'],
  ['general', 'settingsGeneral'],
  ['logs', 'settingsLogs'],
  ['advanced', 'settingsAdvanced'],
  ['about', 'settingsAbout'],
  ['text', 'file'],
  ['activity', 'radar']
]);

export function resolveCatalogIconKey(name: string): string {
  const mapped: string | undefined = LEGACY_ICON_ALIASES.get(name);
  return mapped !== undefined ? mapped : name;
}

export function resolveLuxVectorIcon(name: string): LuxVectorIcon {
  const key: string = resolveCatalogIconKey(name);
  const found: LuxVectorIcon | undefined = LuxIconCatalog.find(key);
  if (found !== undefined) {
    return found;
  }
  return LuxIconCatalog.uiHome;
}

export function resolveIconStrokeWidth(name: LuxIconName, override?: number): number {
  if (override !== undefined) {
    return override;
  }
  const key: string = resolveCatalogIconKey(name);
  if (key === 'feedback') {
    return LuxIconMetrics.strokeFeedback;
  }
  if (key === 'back') {
    return LuxIconMetrics.strokeBack;
  }
  if (
    key === 'settingsGeneral' ||
    key === 'settingsAi' ||
    key === 'settingsMcp' ||
    key === 'settingsLogs' ||
    key === 'settingsAdvanced' ||
    key === 'settingsAbout' ||
    key === 'shield'
  ) {
    return LuxIconMetrics.strokeSettings;
  }
  const vec: LuxVectorIcon = resolveLuxVectorIcon(key);
  if (vec.paths.length > 0 && !vec.paths[0].isFill && vec.paths[0].strokeWidth > 0) {
    return vec.paths[0].strokeWidth;
  }
  return LuxIconMetrics.strokeDefault;
}

export function resolveIconPath(name: LuxIconName): string {
  const vec: LuxVectorIcon = resolveLuxVectorIcon(name);
  return vec.paths.length > 0 ? vec.paths[0].d : '';
}

@Component
export struct LuxIcon {
  @Prop name: LuxIconName = 'home';
  @Prop iconSize: number = LuxIconMetrics.navIconSize;
  @Prop iconColor: ResourceColor = '';
  @Prop strokeWidth?: number = undefined;
  @Prop flagBorderColor?: ResourceColor = undefined;
  @Prop isRtl?: boolean = undefined;
  @StorageProp(LUX_IS_RTL_KEY) private appIsRtl: boolean = false;
  @StorageProp(LUX_THEME_MODE_KEY) private appThemeMode: LuxThemeMode = 'dark';
  @StorageProp(LUX_SYSTEM_DARK_KEY) private appSystemDark: boolean = true;
  @StorageProp(LUX_CONTRAST_MODE_KEY) private appContrast: LuxContrastMode = 'standard';

  private vectorIcon(): LuxVectorIcon {
    return resolveLuxVectorIcon(this.name);
  }

  private viewBoxRect(): LuxViewBoxRect {
    return parseLuxViewBox(this.vectorIcon().viewBox);
  }

  private isDefault24ViewBox(): boolean {
    const vb: LuxViewBoxRect = this.viewBoxRect();
    return vb.width === LuxIconMetrics.viewBoxSize && vb.height === LuxIconMetrics.viewBoxSize;
  }

  private isFlagIcon(): boolean {
    const key: string = resolveCatalogIconKey(this.name);
    if (key.startsWith('flag.')) {
      return true;
    }
    const vb: LuxViewBoxRect = this.viewBoxRect();
    return vb.width === LuxIconMetrics.flagViewBoxWidth &&
      vb.height === LuxIconMetrics.flagViewBoxHeight;
  }

  private resolveFlagBorderColor(): ResourceColor {
    if (this.flagBorderColor !== undefined) {
      return this.flagBorderColor;
    }
    return resolveLuxPalette(this.appThemeMode, this.appSystemDark, this.appContrast).borderStrong;
  }

  private resolveCustomViewPort(): LuxShapeViewPort {
    const vb: LuxViewBoxRect = this.viewBoxRect();
    return buildLuxShapeViewPortRect(vb.width, vb.height);
  }

  private computedHeight(): number {
    const vb: LuxViewBoxRect = this.viewBoxRect();
    if (vb.width > 0 && vb.width !== vb.height) {
      return this.iconSize * (vb.height / vb.width);
    }
    return this.iconSize;
  }

  private shouldMirrorHorizontal(): boolean {
    const rtl: boolean = this.isRtl !== undefined ? this.isRtl : this.appIsRtl;
    return rtl && this.vectorIcon().mirrorInRtl;
  }

  private resolvePathStroke(path: LuxVectorPath): number {
    if (this.strokeWidth !== undefined) {
      return this.strokeWidth;
    }
    if (path.strokeWidth > 0) {
      return path.strokeWidth;
    }
    return resolveIconStrokeWidth(this.name);
  }

  private resolvePathColor(path: LuxVectorPath): ResourceColor {
    return path.colorHex.length > 0 ? path.colorHex : this.iconColor;
  }

  @Builder
  private renderVectorPaths() {
    ForEach(
      this.vectorIcon().paths as LuxVectorPath[],
      (path: LuxVectorPath) => {
        if (path.isFill) {
          Path()
            .commands(path.d)
            .fill(this.resolvePathColor(path))
            .fillOpacity(path.opacity)
            .strokeOpacity(0)
        } else {
          Path()
            .commands(path.d)
            .fillOpacity(0)
            .stroke(this.resolvePathColor(path))
            .strokeOpacity(path.opacity)
            .strokeWidth(toLuxViewBoxPx(this.resolvePathStroke(path)))
            .strokeLineCap(LineCapStyle.Round)
            .strokeLineJoin(LineJoinStyle.Round)
        }
      },
      (_path: LuxVectorPath, idx: number) => `${this.name}_${idx}`
    )
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      if (this.isDefault24ViewBox()) {
        Shape() {
          this.renderVectorPaths()
        }
        .viewPort(buildLuxShapeViewPort(LuxIconMetrics.viewBoxSize))
        .width(this.iconSize)
        .height(this.iconSize)
      } else {
        Shape() {
          this.renderVectorPaths()
        }
        .viewPort(this.resolveCustomViewPort())
        .width(this.iconSize)
        .height(this.computedHeight())
      }
    }
    .width(this.iconSize)
    .height(this.computedHeight())
    .borderRadius(this.isFlagIcon() ? LuxIconMetrics.flagCornerRadius : LuxMetrics.space0)
    .clip(this.isFlagIcon())
    .border(
      this.isFlagIcon()
        ? {
            width: LuxMetrics.hairlineWidth,
            color: this.resolveFlagBorderColor(),
            radius: LuxIconMetrics.flagCornerRadius
          }
        : {
            width: LuxMetrics.borderNone,
            color: this.iconColor
          }
    )
    .scale({ x: this.shouldMirrorHorizontal() ? -1 : 1, y: 1 })
  }
}
