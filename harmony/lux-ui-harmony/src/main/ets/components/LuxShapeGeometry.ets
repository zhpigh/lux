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
 * - The engine then scales the path child by
 *   `scale = contentSize / viewportSize`, so pairing a vp viewport with px
 *   path coordinates shrinks the artwork by exactly `1 / dpr` and leaves it
 *   pinned to the top-left corner of the box.
 *
 * Fix: express the viewport AND the stroke weight in the same unit space as
 * the path commands (viewBox units), so ArkUI's single viewBox transform maps
 * the artwork 1:1 onto the requested box at every device pixel ratio.
 *
 * License: MIT OR Apache-2.0
 */

/**
 * ArkTS strict-mode typed Shape viewport rectangle.
 *
 * Mirrors ArkUI's global `ViewportRect` so the literal passed to
 * `Shape.viewPort(...)` is explicitly typed and never trips
 * `arkts-no-untyped-obj-literals` ([10605038]).
 */
export interface LuxShapeViewPort {
  x: Length;
  y: Length;
  width: Length;
  height: Length;
}

/**
 * Builds the viewport rectangle for a square SVG viewBox.
 *
 * @param viewBoxSize Side length of the source SVG viewBox (e.g. 24 or 512).
 */
export function buildLuxShapeViewPort(viewBoxSize: number): LuxShapeViewPort {
  return {
    x: '0px',
    y: '0px',
    width: `${viewBoxSize}px`,
    height: `${viewBoxSize}px`
  };
}

/**
 * Formats a viewBox-unit metric as a px length.
 *
 * Path commands are measured in raw px, therefore stroke weights must live in
 * the very same space to keep the geometry/stroke ratio identical to the
 * source SVG at any DPR.
 *
 * @param value Metric expressed in viewBox units.
 */
export function toLuxViewBoxPx(value: number): string {
  return `${value}px`;
}
