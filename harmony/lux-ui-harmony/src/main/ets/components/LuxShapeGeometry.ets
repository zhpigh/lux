/**
 * LuxShapeGeometry.ets — ArkUI Shape/Path viewBox geometry helpers.
 *
 * ArkUI unit model (HarmonyOS NEXT ArkUI SDK + ArkUI engine):
 * - `Path().commands(...)` parses SVG path coordinates in raw **px**
 *   (`PathAttribute.commands` is documented "in px"); the path is built
 *   verbatim with no density applied.
 * - `Shape.viewPort(...)` parses a bare number as **vp**
 *   (`ArkTSUtils::ParseJsDimensionVp`), so a `24` viewport becomes
 *   `24 * dpr` device pixels while the path coordinates stay at 24 raw px.
 * - Expressing both viewPort AND strokeWeight in px units matching the source
 *   SVG viewBox ensures 1:1 scaling at every DPR (including 3.5x Pura 90).
 *
 * License: MIT OR Apache-2.0
 */

export interface LuxShapeViewPort {
  x: Length;
  y: Length;
  width: Length;
  height: Length;
}

export interface LuxViewBoxRect {
  readonly x: number;
  readonly y: number;
  readonly width: number;
  readonly height: number;
}

export function buildLuxShapeViewPort(viewBoxSize: number): LuxShapeViewPort {
  return {
    x: '0px',
    y: '0px',
    width: `${viewBoxSize}px`,
    height: `${viewBoxSize}px`
  };
}

export function buildLuxShapeViewPortRect(width: number, height: number): LuxShapeViewPort {
  return {
    x: '0px',
    y: '0px',
    width: `${width}px`,
    height: `${height}px`
  };
}

export function parseLuxViewBox(viewBox: string): LuxViewBoxRect {
  const parts: string[] = viewBox.trim().split(/\s+/);
  if (parts.length >= 4) {
    const x: number = Number(parts[0]);
    const y: number = Number(parts[1]);
    const w: number = Number(parts[2]);
    const h: number = Number(parts[3]);
    if (!isNaN(w) && !isNaN(h) && w > 0 && h > 0) {
      return {
        x: isNaN(x) ? 0 : x,
        y: isNaN(y) ? 0 : y,
        width: w,
        height: h
      };
    }
  }
  return { x: 0, y: 0, width: 24, height: 24 };
}

export function toLuxViewBoxPx(value: number): string {
  return `${value}px`;
}
