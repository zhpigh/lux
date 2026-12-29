/**
 * LuxIcon.ets — Unified 24x24 Monochrome Vector Icon Renderer for ArkUI.
 *
 * Uses pure HarmonyOS ArkUI Path/Shape vector drawing with zero bitmaps or icon fonts.
 * Stroke weights and sizes are read exclusively from LuxIconMetrics in LuxTokens.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxIconMetrics } from '../tokens/LuxTokens';
import { buildLuxShapeViewPort, toLuxViewBoxPx } from './LuxShapeGeometry';

export type LuxIconName =
  | 'feedback'
  | 'settings'
  | 'themeSystem'
  | 'themeLight'
  | 'themeDark'
  | 'back'
  | 'chevronRight'
  | 'chevronDown'
  | 'plus'
  | 'more'
  | 'close'
  | 'search'
  | 'scan'
  | 'shield'
  | 'aiSpark'
  | 'terminal'
  | 'logs'
  | 'advanced'
  | 'about'
  | 'general'
  | 'refresh'
  | 'copy'
  | 'sidebarToggle'
  | 'video'
  | 'mic'
  | 'brain'
  | 'eye'
  | 'image'
  | 'text'
  | 'clock'
  | 'check'
  | 'keyboard'
  | 'message'
  | 'activity'
  | 'home';

const ICON_PATHS: Map<LuxIconName, string> = new Map<LuxIconName, string>([
  ['feedback', 'M11.7 5.2 H6.7 A2.2 2.2 0 0 0 4.5 7.4 V16.8 A2.2 2.2 0 0 0 6.7 19.0 H16.1 A2.2 2.2 0 0 0 18.3 16.8 V11.8 M16.8 4.8 L19.0 7.0 L12.4 13.6 L9.5 14.3 L10.2 11.4 Z'],
  ['settings', 'M12 8.5 A3.5 3.5 0 1 0 12 15.5 A3.5 3.5 0 1 0 12 8.5 M12 3 V5 M12 19 V21 M4.9 4.9 L6.3 6.3 M17.7 17.7 L19.1 19.1 M3 12 H5 M19 12 H21 M4.9 19.1 L6.3 17.7 M17.7 6.3 L19.1 4.9'],
  ['themeSystem', 'M4 5 H20 A1.5 1.5 0 0 1 21.5 6.5 V15.5 A1.5 1.5 0 0 1 20 17 H4 A1.5 1.5 0 0 1 2.5 15.5 V6.5 A1.5 1.5 0 0 1 4 5 M8.5 20 H15.5 M12 17 V20'],
  ['themeLight', 'M12 8 A4 4 0 1 0 12 16 A4 4 0 1 0 12 8 M12 3 V5 M12 19 V21 M3 12 H5 M19 12 H21 M5.6 5.6 L7.0 7.0 M17.0 17.0 L18.4 18.4 M5.6 18.4 L7.0 17.0 M17.0 7.0 L18.4 5.6'],
  ['themeDark', 'M19.5 14.5 A7.5 7.5 0 1 1 9.5 4.5 A6 6 0 0 0 19.5 14.5 Z'],
  ['back', 'M15 18 L9 12 L15 6'],
  ['chevronRight', 'M9 6 L15 12 L9 18'],
  ['chevronDown', 'M6 9 L12 15 L18 9'],
  ['plus', 'M12 5 V19 M5 12 H19'],
  ['more', 'M5 12 A1 1 0 1 0 5.01 12 M12 12 A1 1 0 1 0 12.01 12 M19 12 A1 1 0 1 0 19.01 12'],
  ['close', 'M6 6 L18 18 M18 6 L6 18'],
  ['search', 'M11 5 A6 6 0 1 0 11 17 A6 6 0 1 0 11 5 M15.5 15.5 L20 20'],
  ['scan', 'M4 8 V5.5 A1.5 1.5 0 0 1 5.5 4 H8 M16 4 H18.5 A1.5 1.5 0 0 1 20 5.5 V8 M20 16 V18.5 A1.5 1.5 0 0 1 18.5 20 H16 M8 20 H5.5 A1.5 1.5 0 0 1 4 18.5 V16 M6 12 H18'],
  ['shield', 'M12 3 L19 6 V11.5 C19 16 16 19.3 12 21 C8 19.3 5 16 5 11.5 V6 L12 3 Z'],
  ['aiSpark', 'M12 3 L13.9 8.1 L19 10 L13.9 11.9 L12 17 L10.1 11.9 L5 10 L10.1 8.1 L12 3 Z'],
  ['terminal', 'M4 17 L10 11 L4 5 M12 19 H20'],
  ['logs', 'M4 6 H20 M4 12 H20 M4 18 H14'],
  ['advanced', 'M16 18 L22 12 L16 6 M8 6 L2 12 L8 18'],
  ['about', 'M12 3 A9 9 0 1 0 12 21 A9 9 0 1 0 12 3 M12 11 V16 M12 8 V8.2'],
  ['general', 'M4 7 H7 M11 7 H20 M9 5 A2 2 0 1 0 9 9 A2 2 0 1 0 9 5 M4 17 H13 M17 17 H20 M15 15 A2 2 0 1 0 15 19 A2 2 0 1 0 15 15'],
  ['refresh', 'M20 12 A8 8 0 1 1 17.6 6.3 M20 4 V8.5 H15.5'],
  ['copy', 'M9 9 H18 A1.5 1.5 0 0 1 19.5 10.5 V18.5 A1.5 1.5 0 0 1 18 20 H9 A1.5 1.5 0 0 1 7.5 18.5 V10.5 A1.5 1.5 0 0 1 9 9 M15 9 V6 A1.5 1.5 0 0 0 13.5 4.5 H6 A1.5 1.5 0 0 0 4.5 6 V14 A1.5 1.5 0 0 0 6 15.5 H7.5'],
  ['sidebarToggle', 'M4 5 H20 A1.5 1.5 0 0 1 21.5 6.5 V17.5 A1.5 1.5 0 0 1 20 19 H4 A1.5 1.5 0 0 1 2.5 17.5 V6.5 A1.5 1.5 0 0 1 4 5 M9 5 V19'],
  ['video', 'M3.5 7.5 H14.5 A1.5 1.5 0 0 1 16 9 V15 A1.5 1.5 0 0 1 14.5 16.5 H3.5 A1.5 1.5 0 0 1 2 15 V9 A1.5 1.5 0 0 1 3.5 7.5 M16 10.5 L21 7.5 V16.5 L16 13.5'],
  ['mic', 'M12 4 A3 3 0 0 0 9 7 V12 A3 3 0 0 0 15 12 V7 A3 3 0 0 0 12 4 M6.5 11.5 A5.5 5.5 0 0 0 17.5 11.5 M12 17 V20.5 M9 20.5 H15'],
  ['brain', 'M9.5 5 A3 3 0 0 0 6.5 8 C5 8.5 4.5 10.5 5.5 12 C4.8 13.5 5.5 15.5 7 16 A3 3 0 0 0 11.5 18 V6 A2.5 2.5 0 0 0 9.5 5 M14.5 5 A3 3 0 0 1 17.5 8 C19 8.5 19.5 10.5 18.5 12 C19.2 13.5 18.5 15.5 17 16 A3 3 0 0 1 12.5 18 V6 A2.5 2.5 0 0 1 14.5 5'],
  ['eye', 'M2.5 12 C5 7.5 8.5 5.5 12 5.5 C15.5 5.5 19 7.5 21.5 12 C19 16.5 15.5 18.5 12 18.5 C8.5 18.5 5 16.5 2.5 12 Z M12 9.5 A2.5 2.5 0 1 0 12 14.5 A2.5 2.5 0 1 0 12 9.5'],
  ['image', 'M4 5 H20 A1.5 1.5 0 0 1 21.5 6.5 V17.5 A1.5 1.5 0 0 1 20 19 H4 A1.5 1.5 0 0 1 2.5 17.5 V6.5 A1.5 1.5 0 0 1 4 5 M8.5 9.5 A1.5 1.5 0 1 0 8.5 12.5 A1.5 1.5 0 1 0 8.5 9.5 M4 17 L9.5 12 L13.5 15.5 L16.5 13 L20 17'],
  ['text', 'M5 6 H19 M12 6 V19 M9 19 H15'],
  ['clock', 'M12 3.5 A8.5 8.5 0 1 0 12 20.5 A8.5 8.5 0 1 0 12 3.5 M12 7.5 V12 L15 14'],
  ['check', 'M5 12.5 L9.5 17 L19 7.5'],
  ['keyboard', 'M3.5 6.5 H20.5 A1.5 1.5 0 0 1 22 8 V16 A1.5 1.5 0 0 1 20.5 17.5 H3.5 A1.5 1.5 0 0 1 2 16 V8 A1.5 1.5 0 0 1 3.5 6.5 M6 10 H8 M11 10 H13 M16 10 H18 M7 14 H17'],
  ['message', 'M4.5 5.5 H19.5 A1.5 1.5 0 0 1 21 7 V15.5 A1.5 1.5 0 0 1 19.5 17 H9 L4.5 20.5 V17 A1.5 1.5 0 0 1 3 15.5 V7 A1.5 1.5 0 0 1 4.5 5.5 Z'],
  ['activity', 'M3 12 H7 L9.5 6 L14.5 18 L17 12 H21'],
  ['home', 'M4 11 L12 4 L20 11 V19 A1.5 1.5 0 0 1 18.5 20.5 H5.5 A1.5 1.5 0 0 1 4 19 V11 Z']
]);

export function resolveIconStrokeWidth(name: LuxIconName, override?: number): number {
  if (override !== undefined) {
    return override;
  }
  if (name === 'feedback') {
    return LuxIconMetrics.strokeFeedback;
  }
  if (name === 'back') {
    return LuxIconMetrics.strokeBack;
  }
  if (
    name === 'general' ||
    name === 'aiSpark' ||
    name === 'terminal' ||
    name === 'shield' ||
    name === 'logs' ||
    name === 'advanced' ||
    name === 'about'
  ) {
    return LuxIconMetrics.strokeSettings;
  }
  return LuxIconMetrics.strokeDefault;
}

export function resolveIconPath(name: LuxIconName): string {
  const path: string | undefined = ICON_PATHS.get(name);
  return path !== undefined ? path : '';
}

@Component
export struct LuxIcon {
  @Prop name: LuxIconName = 'home';
  @Prop iconSize: number = LuxIconMetrics.navIconSize;
  @Prop iconColor: ResourceColor = '';
  @Prop strokeWidth?: number = undefined;

  build() {
    Shape() {
      Path()
        .commands(resolveIconPath(this.name))
        .fillOpacity(0)
        .stroke(this.iconColor)
        .strokeWidth(toLuxViewBoxPx(resolveIconStrokeWidth(this.name, this.strokeWidth)))
        .strokeLineCap(LineCapStyle.Round)
        .strokeLineJoin(LineJoinStyle.Round)
    }
    .viewPort(buildLuxShapeViewPort(LuxIconMetrics.viewBoxSize))
    .width(this.iconSize)
    .height(this.iconSize)
  }
}
