/**
 * LuxPalettes.ets — Layer 0 Color Palettes (Dark / Light / High-Contrast Dark & Light).
 *
 * Re-exported by LuxTokens.ets as the sole color Single Source of Truth (SSOT).
 * 100% aligned with jvs-global-visual-standard.md & lux-tokens.json.
 *
 * License: MIT OR Apache-2.0
 */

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

export const LUX_DARK_PALETTE: LuxColorPalette = {
  bgCanvas: '#0A0A0A',
  bgCanvasMobileGrouped: '#0A0A0A',
  bgSidebar: '#111111',
  bgCard: '#161616',
  bgCard2: '#1F1F1F',
  bgHoverSurface: '#2A2A2A',
  bgTrack: '#0E0E0E',
  bgExpand: '#0E0E0E',
  bgElevated: '#222224',
  bgPopMenu: '#222224',
  bgInput: '#161616',
  segThumb: '#2A2A2A',
  bgScrim: 'rgba(0, 0, 0, 0.58)',
  oledBlack: '#000000',

  textPrimary: '#F5F5F5',
  textSecondary: '#B5B5B5',
  textMuted: '#888888',
  textDisabled: '#555555',
  pillActive: '#F5F5F5',
  pillActiveText: '#0A0A0A',

  border: 'rgba(255, 255, 255, 0.11)',
  borderStrong: 'rgba(255, 255, 255, 0.17)',
  segOuterBorder: 'rgba(255, 255, 255, 0.08)',
  cardCatchlight: 'rgba(255, 255, 255, 0.06)',
  cardShadow: 'rgba(0, 0, 0, 0.28)',
  segThumbShadow: 'rgba(0, 0, 0, 0.28)',
  segThumbTopHighlight: 'rgba(255, 255, 255, 0.10)',
  overlayShadow: 'rgba(0, 0, 0, 0.48)',

  navHover: 'rgba(255, 255, 255, 0.06)',
  navActive: 'rgba(255, 255, 255, 0.11)',
  resizerHover: 'rgba(128, 128, 128, 0.18)',
  resizerActive: 'rgba(128, 128, 128, 0.28)',

  switchOffTrack: 'rgba(255, 255, 255, 0.22)',
  switchOffKnob: '#9A9A9A',
  switchOnTrack: '#F5F5F5',
  switchOnKnob: '#0A0A0A',

  statusGreen: '#30D158',
  statusGreenSoft: 'rgba(48, 209, 88, 0.14)',
  statusBlue: '#64D2FF',
  statusBlueSoft: 'rgba(100, 210, 255, 0.14)',
  statusYellow: '#FFD60A',
  statusYellowSoft: 'rgba(255, 214, 10, 0.16)',
  statusRed: '#FF453A',
  statusRedSoft: 'rgba(255, 69, 58, 0.20)',
  focusRing: 'rgba(245, 245, 245, 0.24)',
  transparent: 'rgba(0, 0, 0, 0.0)'
};

export const LUX_LIGHT_PALETTE: LuxColorPalette = {
  bgCanvas: '#FAFAFB',
  bgCanvasMobileGrouped: '#F7F7F9',
  bgSidebar: '#F6F7F9',
  bgCard: '#FFFFFF',
  bgCard2: '#F4F5F8',
  bgHoverSurface: '#ECEEF2',
  bgTrack: '#ECEEF2',
  bgExpand: '#F5F6F8',
  bgElevated: '#FFFFFF',
  bgPopMenu: '#FFFFFF',
  bgInput: '#FFFFFF',
  segThumb: '#FFFFFF',
  bgScrim: 'rgba(15, 23, 42, 0.28)',
  oledBlack: '#000000',

  textPrimary: '#0F1115',
  textSecondary: '#454B54',
  textMuted: '#68707C',
  textDisabled: '#A0A8B4',
  pillActive: '#111318',
  pillActiveText: '#FFFFFF',

  border: 'rgba(15, 23, 42, 0.095)',
  borderStrong: 'rgba(15, 23, 42, 0.145)',
  segOuterBorder: 'rgba(15, 23, 42, 0.07)',
  cardCatchlight: 'rgba(255, 255, 255, 0.0)',
  cardShadow: 'rgba(15, 23, 42, 0.045)',
  segThumbShadow: 'rgba(15, 23, 42, 0.07)',
  segThumbTopHighlight: 'rgba(255, 255, 255, 0.0)',
  overlayShadow: 'rgba(15, 23, 42, 0.14)',

  navHover: 'rgba(15, 23, 42, 0.045)',
  navActive: 'rgba(15, 23, 42, 0.08)',
  resizerHover: 'rgba(128, 128, 128, 0.18)',
  resizerActive: 'rgba(128, 128, 128, 0.28)',

  switchOffTrack: 'rgba(15, 23, 42, 0.18)',
  switchOffKnob: '#FFFFFF',
  switchOnTrack: '#111318',
  switchOnKnob: '#FFFFFF',

  statusGreen: '#248A3D',
  statusGreenSoft: 'rgba(36, 138, 61, 0.10)',
  statusBlue: '#0071E3',
  statusBlueSoft: 'rgba(0, 113, 227, 0.10)',
  statusYellow: '#B25000',
  statusYellowSoft: 'rgba(178, 80, 0, 0.12)',
  statusRed: '#D70015',
  statusRedSoft: 'rgba(215, 0, 21, 0.12)',
  focusRing: 'rgba(17, 19, 24, 0.20)',
  transparent: 'rgba(0, 0, 0, 0.0)'
};

export const LUX_HIGH_CONTRAST_DARK_PALETTE: LuxColorPalette = {
  bgCanvas: '#000000',
  bgCanvasMobileGrouped: '#000000',
  bgSidebar: '#0A0A0A',
  bgCard: '#121212',
  bgCard2: '#1C1C1C',
  bgHoverSurface: '#2C2C2C',
  bgTrack: '#0A0A0A',
  bgExpand: '#0A0A0A',
  bgElevated: '#1C1C1E',
  bgPopMenu: '#1C1C1E',
  bgInput: '#121212',
  segThumb: '#333333',
  bgScrim: 'rgba(0, 0, 0, 0.72)',
  oledBlack: '#000000',

  textPrimary: '#FFFFFF',
  textSecondary: '#E0E0E0',
  textMuted: '#B8B8B8',
  textDisabled: '#787878',
  pillActive: '#FFFFFF',
  pillActiveText: '#000000',

  border: 'rgba(255, 255, 255, 0.34)',
  borderStrong: 'rgba(255, 255, 255, 0.56)',
  segOuterBorder: 'rgba(255, 255, 255, 0.32)',
  cardCatchlight: 'rgba(255, 255, 255, 0.14)',
  cardShadow: 'rgba(0, 0, 0, 0.48)',
  segThumbShadow: 'rgba(0, 0, 0, 0.48)',
  segThumbTopHighlight: 'rgba(255, 255, 255, 0.20)',
  overlayShadow: 'rgba(0, 0, 0, 0.68)',

  navHover: 'rgba(255, 255, 255, 0.12)',
  navActive: 'rgba(255, 255, 255, 0.22)',
  resizerHover: 'rgba(255, 255, 255, 0.28)',
  resizerActive: 'rgba(255, 255, 255, 0.44)',

  switchOffTrack: 'rgba(255, 255, 255, 0.38)',
  switchOffKnob: '#D4D4D4',
  switchOnTrack: '#FFFFFF',
  switchOnKnob: '#000000',

  statusGreen: '#34E065',
  statusGreenSoft: 'rgba(52, 224, 101, 0.22)',
  statusBlue: '#78DCFF',
  statusBlueSoft: 'rgba(120, 220, 255, 0.22)',
  statusYellow: '#FFE140',
  statusYellowSoft: 'rgba(255, 225, 64, 0.24)',
  statusRed: '#FF6961',
  statusRedSoft: 'rgba(255, 105, 97, 0.26)',
  focusRing: 'rgba(255, 255, 255, 0.55)',
  transparent: 'rgba(0, 0, 0, 0.0)'
};

export const LUX_HIGH_CONTRAST_LIGHT_PALETTE: LuxColorPalette = {
  bgCanvas: '#FFFFFF',
  bgCanvasMobileGrouped: '#F4F4F6',
  bgSidebar: '#F2F3F5',
  bgCard: '#FFFFFF',
  bgCard2: '#ECEEF2',
  bgHoverSurface: '#E0E3EA',
  bgTrack: '#E2E5EC',
  bgExpand: '#ECEEF2',
  bgElevated: '#FFFFFF',
  bgPopMenu: '#FFFFFF',
  bgInput: '#FFFFFF',
  segThumb: '#FFFFFF',
  bgScrim: 'rgba(0, 0, 0, 0.44)',
  oledBlack: '#000000',

  textPrimary: '#000000',
  textSecondary: '#22262C',
  textMuted: '#424852',
  textDisabled: '#707784',
  pillActive: '#000000',
  pillActiveText: '#FFFFFF',

  border: 'rgba(0, 0, 0, 0.32)',
  borderStrong: 'rgba(0, 0, 0, 0.52)',
  segOuterBorder: 'rgba(0, 0, 0, 0.30)',
  cardCatchlight: 'rgba(255, 255, 255, 0.0)',
  cardShadow: 'rgba(0, 0, 0, 0.12)',
  segThumbShadow: 'rgba(0, 0, 0, 0.16)',
  segThumbTopHighlight: 'rgba(255, 255, 255, 0.0)',
  overlayShadow: 'rgba(0, 0, 0, 0.24)',

  navHover: 'rgba(0, 0, 0, 0.08)',
  navActive: 'rgba(0, 0, 0, 0.16)',
  resizerHover: 'rgba(0, 0, 0, 0.24)',
  resizerActive: 'rgba(0, 0, 0, 0.38)',

  switchOffTrack: 'rgba(0, 0, 0, 0.36)',
  switchOffKnob: '#FFFFFF',
  switchOnTrack: '#000000',
  switchOnKnob: '#FFFFFF',

  statusGreen: '#176E2E',
  statusGreenSoft: 'rgba(23, 110, 46, 0.16)',
  statusBlue: '#0055B3',
  statusBlueSoft: 'rgba(0, 85, 179, 0.16)',
  statusYellow: '#8A3E00',
  statusYellowSoft: 'rgba(138, 62, 0, 0.18)',
  statusRed: '#A80010',
  statusRedSoft: 'rgba(168, 0, 16, 0.18)',
  focusRing: 'rgba(0, 0, 0, 0.45)',
  transparent: 'rgba(0, 0, 0, 0.0)'
};
