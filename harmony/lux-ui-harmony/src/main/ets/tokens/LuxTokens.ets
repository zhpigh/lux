/**
 * LuxTokens.ets — Layer 0 Single Source of Truth (SSOT) for @lux-ui/harmony.
 *
 * 100% aligned with lux-tokens.json, jvs-global-visual-standard.md,
 * unified-component-metrics-ssot.md, and jvs-motion-orb-dynamic-island.md.
 *
 * HarmonyOS NEXT 3.5x DPR Optical Rule:
 * - Main canvas & floating overlays MUST remain 100% solid opaque (alpha = 1.0)
 *   to prevent top status-bar / window-band bleed on 3.5x DPR displays.
 * - Zero magic numbers permitted outside tokens/.
 *
 * License: MIT OR Apache-2.0
 */

export {
  LuxColorPalette,
  LUX_DARK_PALETTE,
  LUX_LIGHT_PALETTE,
  LUX_HIGH_CONTRAST_DARK_PALETTE,
  LUX_HIGH_CONTRAST_LIGHT_PALETTE
} from './LuxPalettes';

export class LuxHarmonyOptics {
  static readonly referenceDpr: number = 3.5;
  static readonly solidAlpha: number = 1.0;
  static readonly disabledLeafOpacity: number = 0.5;
  static readonly hairlineVp: number = 0.5;
  static readonly hairlinePxAt35Dpr: number = 1.75;
  static readonly topBandOpaqueGuardHeight: number = 44;
  static readonly enableTopBandSolidFill: boolean = true;
}

export class LuxMetrics {
  // Control heights (vp)
  static readonly btnXsHeight: number = 24;
  static readonly controlSmHeight: number = 28;
  static readonly segHeight: number = 28;
  static readonly segInnerHeight: number = 23;
  static readonly btnMdHeight: number = 32;
  static readonly navItemHeight: number = 36;
  static readonly liveCapsuleBtnHeight: number = 38;
  static readonly touchMinHeight: number = 44;
  static readonly bottomTabBarHeight: number = 56;
  static readonly orbDiameter: number = 48;

  // Switch geometry (vp)
  static readonly switchWidth: number = 36;
  static readonly switchHeight: number = 20;
  static readonly switchKnobSize: number = 16;
  static readonly switchPadding: number = 2;
  static readonly switchSmWidth: number = 28;
  static readonly switchSmHeight: number = 16;
  static readonly switchSmKnobSize: number = 12;

  // Sidebar & split layout widths (vp)
  static readonly sidebarExpandedWidth: number = 156;
  static readonly sidebarCollapsedWidth: number = 72;
  static readonly sidebarMinWidth: number = 118;
  static readonly sidebarMaxWidth: number = 240;
  static readonly sidebarCollapseThreshold: number = 96;
  static readonly settingsSidebarDefaultWidth: number = 184;
  static readonly settingsSidebarMinWidth: number = 156;
  static readonly settingsSidebarMaxWidth: number = 260;
  static readonly resizerHitWidth: number = 6;
  static readonly resizerMarginOffset: number = -3;

  // Adaptive breakpoints (vp)
  static readonly phoneMaxWidth: number = 600;
  static readonly foldableMaxWidth: number = 900;
  static readonly tabletMaxWidth: number = 1120;
  static readonly contentMaxWidth: number = 820;
  static readonly settingsMaxWidth: number = 720;
  static readonly dualListPaneWidth: number = 268;

  // Overlays & containers (vp)
  static readonly modalSmWidth: number = 420;
  static readonly modalMdWidth: number = 520;
  static readonly mobileModalMaxWidth: number = 352;
  static readonly drawerWidth: number = 420;
  static readonly popMenuMinWidth: number = 168;
  static readonly popMenuMaxWidth: number = 280;
  static readonly popMenuMaxHeight: number = 300;
  static readonly popMenuArrowSize: number = 8;
  static readonly toastMaxWidth: number = 420;
  static readonly sheetHandleWidth: number = 36;
  static readonly sheetHandleHeight: number = 4;
  static readonly liveIslandWidth: number = 364;
  static readonly liveIslandControllingHeight: number = 156;
  static readonly liveIslandApprovalHeight: number = 164;

  // Hairlines & borders (vp)
  static readonly borderNone: number = 0;
  static readonly hairlineWidth: number = 0.5;
  static readonly highContrastBorderWidth: number = 1.0;
  static readonly segOuterBorderWidth: number = 0.5;
  static readonly segThumbBorderWidth: number = 0;
  static readonly auraRingWidth: number = 1.5;
  static readonly focusRingWidth: number = 2;

  // Status dots & progress (vp)
  static readonly statusDotSize: number = 6;
  static readonly statusDotLgSize: number = 7;
  static readonly approvalDotSize: number = 8;
  static readonly progressBarHeight: number = 2;
  static readonly quotaRingSize: number = 16;
  static readonly sparklineHeight: number = 72;

  // Concentric radii (vp)
  static readonly radiusThumb: number = 5;
  static readonly radiusBtnXs: number = 6;
  static readonly radiusControl: number = 7;
  static readonly radiusSm: number = 8;
  static readonly radiusMd: number = 12;
  static readonly radiusLg: number = 16;
  static readonly radiusSheet: number = 20;
  static readonly radiusIslandCompact: number = 18;
  static readonly radiusIslandExpanded: number = 44;
  static readonly radiusCapsule: number = 999;

  // Spacing rhythm (vp)
  static readonly space0: number = 0;
  static readonly space1: number = 4;
  static readonly space2: number = 8;
  static readonly space3: number = 12;
  static readonly space4: number = 16;
  static readonly space5: number = 20;
  static readonly space6: number = 24;
  static readonly space8: number = 32;
  static readonly segPadding: number = 2;
  static readonly segGap: number = 2;
  static readonly btnXsPadX: number = 8;
  static readonly btnSmPadX: number = 10;
  static readonly btnMdPadX: number = 12;
  static readonly popMenuPadding: number = 5;
  static readonly listRowMinHeight: number = 44;
  static readonly scanDiscoveredRowLimit: number = 3;
}

export class LuxTypography {
  static readonly displaySize: number = 28;
  static readonly pageTitleSize: number = 20;
  static readonly sectionTitleSize: number = 16;
  static readonly bodySize: number = 14;
  static readonly navItemSize: number = 13;
  static readonly btnMdSize: number = 12.5;
  static readonly captionSize: number = 12;
  static readonly btnXsSize: number = 11.5;
  static readonly microSize: number = 11;

  static readonly lineHeightTight: number = 24;
  static readonly lineHeightSection: number = 22;
  static readonly lineHeightBody: number = 21;
  static readonly lineHeightCaption: number = 17;

  static readonly fontFamilySans: string = 'HarmonyOS Sans';
  static readonly fontFamilyMono: string = 'HarmonyOS Sans Mono';
  static readonly tabularNumsFeature: string = "'tnum' 1";
}

export class LuxIconMetrics {
  static readonly backIconSize: number = 15;
  static readonly settingsNavIconSize: number = 16;
  static readonly compactIconSize: number = 16;
  static readonly navIconSize: number = 18;
  static readonly collapsedThemeIconSize: number = 18;
  static readonly feedbackIconSize: number = 19;
  static readonly orbBrandSize: number = 24;
  static readonly brandTileSize: number = 28;

  static readonly strokeFeedback: number = 1.3;
  static readonly strokeSettings: number = 1.45;
  static readonly strokeBack: number = 1.5;
  static readonly strokeDefault: number = 1.6;
  static readonly strokeNav: number = 1.65;

  static readonly viewBoxSize: number = 24;
  static readonly brandViewBoxSize: number = 512;
}

export class LuxMotion {
  static readonly targetRefreshHz: number = 120;
  static readonly durationInstantMs: number = 90;
  static readonly durationFastMs: number = 150;
  static readonly durationNormalMs: number = 200;
  static readonly durationSlowMs: number = 260;
  static readonly durationPageMs: number = 320;
  static readonly toastAutoDismissMs: number = 3200;

  // jvs Baize B5 380ms brand motion exact SSOT
  static readonly brandClickDurationMs: number = 380;
  static readonly brandClickThrottleMs: number = 1200;
  static readonly brandManeDelayMs: number = 30;
  static readonly brandPhase1Ms: number = 129;
  static readonly brandPhase2Ms: number = 129;
  static readonly brandPhase3Ms: number = 122;
  static readonly brandBodyPivotX: number = 242;
  static readonly brandBodyPivotY: number = 278;
  static readonly brandManePivotX: number = 204;
  static readonly brandManePivotY: number = 262;
  static readonly brandBodyPeakRotateDeg: number = -4.0;
  static readonly brandBodyPeakTranslateY: number = -4.0;
  static readonly brandBodySettleRotateDeg: number = 1.0;
  static readonly brandBodySettleTranslateY: number = 0.5;
  static readonly brandManePeakRotateDeg: number = 6.5;
  static readonly brandManePeakScale: number = 1.025;
  static readonly brandManeSettleRotateDeg: number = -1.2;
  static readonly brandManeOpacity: number = 0.54;

  // 120Hz critically damped spring parameters
  static readonly springStiffness: number = 420;
  static readonly springDamping: number = 34;
  static readonly springMass: number = 0.9;
  static readonly wakeOrbDurationMs: number = 420;
  static readonly auraSpinDurationMs: number = 1600;
  static readonly approvalPulseDurationMs: number = 2400;
  static readonly reducedMotionDurationMs: number = 1;
}

export class LuxZIndex {
  static readonly base: number = 0;
  static readonly sticky: number = 20;
  static readonly resizer: number = 35;
  static readonly sidebar: number = 40;
  static readonly popover: number = 60;
  static readonly drawer: number = 80;
  static readonly modal: number = 100;
  static readonly toast: number = 120;
}
