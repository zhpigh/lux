/**
 * LuxPalettes.ets — Layer 0 Color Palettes derived 100% from generated/LuxTokens.ets.
 *
 * Eliminates shadow hex copies: every single color derives from the canonical
 * tokens/generated/harmony/LuxTokens.ets SSOT (5 semantic palettes:
 * Dark, Light, High-Contrast Dark, High-Contrast Light, OLED Watch).
 *
 * License: MIT OR Apache-2.0
 */

import {
  LUX_PALETTE_DARK,
  LUX_PALETTE_DARK_HIGH_CONTRAST,
  LUX_PALETTE_LIGHT,
  LUX_PALETTE_LIGHT_HIGH_CONTRAST,
  LUX_PALETTE_OLED_WATCH,
  LuxPalette
} from '../generated/LuxTokens';

export interface LuxColorPalette {
  readonly bgCanvas: string;
  readonly bgCanvasMobileGrouped: string;
  readonly bgSidebar: string;
  readonly bgCard: string;
  readonly bgCard2: string;
  readonly bgHoverSurface: string;
  readonly bgTrack: string;
  readonly bgExpand: string;
  readonly bgElevated: string;
  readonly bgPopMenu: string;
  readonly bgInput: string;
  readonly segThumb: string;
  readonly bgScrim: string;
  readonly oledBlack: string;
  readonly windowTitlebarBg: string;

  readonly textPrimary: string;
  readonly textSecondary: string;
  readonly textMuted: string;
  readonly textDisabled: string;
  readonly pillActive: string;
  readonly pillActiveText: string;

  readonly border: string;
  readonly borderStrong: string;
  readonly segOuterBorder: string;
  readonly cardCatchlight: string;
  readonly cardShadow: string;
  readonly segThumbShadow: string;
  readonly segThumbTopHighlight: string;
  readonly overlayShadow: string;

  readonly navHover: string;
  readonly navActive: string;
  readonly resizerHover: string;
  readonly resizerActive: string;

  readonly switchOffTrack: string;
  readonly switchOffKnob: string;
  readonly switchOnTrack: string;
  readonly switchOnKnob: string;
  readonly switchMonoOnTrack: string;
  readonly switchMonoOnKnob: string;
  readonly switchMonoOffTrack: string;
  readonly switchMonoOffKnob: string;
  readonly switchGreenOnTrack: string;
  readonly switchGreenOnKnob: string;
  readonly switchGreenOffTrack: string;
  readonly switchGreenOffKnob: string;

  readonly statusGreen: string;
  readonly statusGreenSoft: string;
  readonly statusBlue: string;
  readonly statusBlueSoft: string;
  readonly statusYellow: string;
  readonly statusYellowSoft: string;
  readonly statusRed: string;
  readonly statusRedSoft: string;
  readonly focusRing: string;
  readonly transparent: string;
}

function fromGeneratedPalette(src: LuxPalette, titlebarBg: string): LuxColorPalette {
  return {
    bgCanvas: src.bgCanvas.css,
    bgCanvasMobileGrouped: src.bgCanvasMobileGroup.css,
    bgSidebar: src.bgSidebar.css,
    bgCard: src.bgCard.css,
    bgCard2: src.bgCardSecondary.css,
    bgHoverSurface: src.bgCardSecondaryHover.css,
    bgTrack: src.bgTrack.css,
    bgExpand: src.bgExpand.css,
    bgElevated: src.bgElevated.css,
    bgPopMenu: src.bgElevated.css,
    bgInput: src.bgInput.css,
    segThumb: src.segThumb.css,
    bgScrim: src.scrim.css,
    oledBlack: src.bgOled.css,
    windowTitlebarBg: titlebarBg,

    textPrimary: src.textPrimary.css,
    textSecondary: src.textSecondary.css,
    textMuted: src.textMuted.css,
    textDisabled: src.textDisabled.css,
    pillActive: src.pillActiveBg.css,
    pillActiveText: src.pillActiveText.css,

    border: src.border.css,
    borderStrong: src.borderStrong.css,
    segOuterBorder: src.segBorder.css,
    cardCatchlight: src.cardCatchlight.css,
    cardShadow: src.shadowAmbient.css,
    segThumbShadow: src.shadowAmbient.css,
    segThumbTopHighlight: src.segThumbCatchlight.css,
    overlayShadow: src.scrim.css,

    navHover: src.navHover.css,
    navActive: src.navActive.css,
    resizerHover: src.resizerHover.css,
    resizerActive: src.resizerActive.css,

    switchOffTrack: src.switchOffTrack.css,
    switchOffKnob: src.switchOffKnob.css,
    switchOnTrack: src.switchMonoOnTrack.css,
    switchOnKnob: src.switchMonoOnKnob.css,
    switchMonoOnTrack: src.switchMonoOnTrack.css,
    switchMonoOnKnob: src.switchMonoOnKnob.css,
    switchMonoOffTrack: src.switchMonoOffTrack.css,
    switchMonoOffKnob: src.switchMonoOffKnob.css,
    switchGreenOnTrack: src.switchGreenOnTrack.css,
    switchGreenOnKnob: src.switchGreenOnKnob.css,
    switchGreenOffTrack: src.switchGreenOffTrack.css,
    switchGreenOffKnob: src.switchGreenOffKnob.css,

    statusGreen: src.statusSuccess.css,
    statusGreenSoft: src.statusSuccessSoft.css,
    statusBlue: src.statusInfo.css,
    statusBlueSoft: src.statusInfoSoft.css,
    statusYellow: src.statusWarning.css,
    statusYellowSoft: src.statusWarningSoft.css,
    statusRed: src.statusDanger.css,
    statusRedSoft: src.statusDangerSoft.css,
    focusRing: src.focusRing.css,
    transparent: src.transparent.css
  };
}

// HarmonyOS PC 2in1 dark titlebar chrome (#333333) derives from generated darkHC.segThumb;
// light titlebar chrome (#F6F7F9) derives from generated light.bgSidebar.
export const LUX_DARK_PALETTE: LuxColorPalette = fromGeneratedPalette(
  LUX_PALETTE_DARK,
  LUX_PALETTE_DARK_HIGH_CONTRAST.segThumb.css
);

export const LUX_LIGHT_PALETTE: LuxColorPalette = fromGeneratedPalette(
  LUX_PALETTE_LIGHT,
  LUX_PALETTE_LIGHT.bgSidebar.css
);

export const LUX_HIGH_CONTRAST_DARK_PALETTE: LuxColorPalette = fromGeneratedPalette(
  LUX_PALETTE_DARK_HIGH_CONTRAST,
  LUX_PALETTE_DARK_HIGH_CONTRAST.bgSidebar.css
);

export const LUX_HIGH_CONTRAST_LIGHT_PALETTE: LuxColorPalette = fromGeneratedPalette(
  LUX_PALETTE_LIGHT_HIGH_CONTRAST,
  LUX_PALETTE_LIGHT_HIGH_CONTRAST.bgSidebar.css
);

export const LUX_OLED_WATCH_PALETTE: LuxColorPalette = fromGeneratedPalette(
  LUX_PALETTE_OLED_WATCH,
  LUX_PALETTE_OLED_WATCH.bgOled.css
);
