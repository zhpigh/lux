/**
 * LuxTokens.ets — Layer 0 Single Source of Truth (SSOT) for @lux-ui/harmony.
 *
 * Directly wired to tokens/generated/harmony/LuxTokens.ets (v2.0.0) with zero
 * shadow token copies. Enforces HarmonyOS NEXT 3.5x DPR optical invariants
 * and 3-form-factor (PC 2in1 / Tablet / Phone) metric contracts.
 *
 * License: MIT OR Apache-2.0
 */

import {
  clampCornerRadius as genClampCornerRadius,
  LUX_TOKENS_VERSION,
  LuxFormFactors as GenFormFactors,
  LuxMaterials as GenMaterials,
  LuxMetrics as GenMetrics,
  LuxMotion as GenMotion,
  LuxTypography as GenTypography,
  LuxZIndex as GenZIndex
} from '../generated/LuxTokens';

export {
  LuxColorPalette,
  LUX_DARK_PALETTE,
  LUX_LIGHT_PALETTE,
  LUX_HIGH_CONTRAST_DARK_PALETTE,
  LUX_HIGH_CONTRAST_LIGHT_PALETTE,
  LUX_OLED_WATCH_PALETTE
} from './LuxPalettes';

export {
  LUX_TOKENS_VERSION,
  LUX_BIDI_LTR_ISOLATE_START,
  LUX_BIDI_LTR_ISOLATE_END,
  LuxTheme as LuxGeneratedTheme,
  LuxSwitchTone as LuxGeneratedSwitchTone,
  LuxMaterialKind,
  LuxComponent,
  LuxComponentStyle,
  LuxFormFactor as LuxGeneratedFormFactor,
  LuxInputModality,
  LuxDensityTier,
  LuxFormFactorSpec,
  LuxFormFactors as LuxGeneratedFormFactors,
  getLuxPalette,
  getLuxComponentStyle
} from '../generated/LuxTokens';

export function clampCornerRadius(r: number, width: number, height: number): number {
  return genClampCornerRadius(r, width, height);
}

export class LuxHarmonyOptics {
  static readonly referenceDpr: number = 3.5;
  static readonly solidAlpha: number = GenMaterials.minOpaqueOpacity;
  static readonly minAncestorOpacity: number = GenMaterials.minAncestorOpacity;
  static readonly allowBackdropBlurOnOpaque: boolean = GenMaterials.allowBackdropBlurOnOpaque;
  static readonly disabledLeafOpacity: number = 0.5;
  static readonly hairlineVp: number = GenMetrics.hairline2x;
  static readonly hairlinePxAt35Dpr: number = 1.75;
  static readonly topBandOpaqueGuardHeight: number = 44;
  static readonly enableTopBandSolidFill: boolean = true;
}

export class LuxFormFactorMetrics {
  // Phone (< 600vp) SSOT metrics from tokens/lux-tokens.json
  static readonly phoneTabBarHeight: number = 52;
  static readonly phoneTabIcon: number = 22;
  static readonly phoneTabIconFrame: number = 22;
  static readonly phoneTabLabelSize: number = 10.5;
  static readonly phoneTabItemGap: number = 3;
  static readonly phoneInsetRowMinHeight: number = 52;
  static readonly phoneSheetHandleWidth: number = 36;
  static readonly phoneSheetHandleHeight: number = 4;
  static readonly phoneSheetTopRadius: number = GenMetrics.radiusSheet;
  static readonly phoneLargeTitleSize: number = GenTypography.display.size;
  static readonly phoneMinInputFontSize: number = 16;

  // Tablet / Unfolded Foldable (600-1119vp) SSOT metrics
  static readonly tabletRailWidth: number = GenMetrics.sidebarCollapsedWidth;
  static readonly tabletMasterDetailBreakpoint: number = 900;
  static readonly tabletFormSheetWidth: number = 540;
  static readonly tabletSettingsSidebarWidth: number = GenMetrics.settingsSidebarDefaultWidth;
  static readonly tabletTouchMinTarget: number = GenFormFactors.tablet.minTargetPx;
  static readonly tabletPopoverMaxWidth: number = 320;

  // PC 2in1 (>= 1120vp) SSOT metrics
  static readonly pcSidebarWidth: number = GenMetrics.sidebarDefaultWidth;
  static readonly pcSidebarCollapsedWidth: number = GenMetrics.sidebarCollapsedWidth;
  static readonly pcSettingsSidebarWidth: number = GenMetrics.settingsSidebarDefaultWidth;
  static readonly pcModalWidth: number = GenMetrics.modalWidth;
  static readonly pcCmdkWidth: number = GenMetrics.cmdkWidth;
  static readonly pcTitlebarHeight: number = 38;
  static readonly pcSystemButtonsInset: number = 140;
}

export interface LuxFormFactorMetricsData {
  readonly phoneTabBarHeight: number;
  readonly phoneTabIcon: number;
  readonly phoneTabIconFrame: number;
  readonly phoneTabLabelSize: number;
  readonly phoneTabItemGap: number;
  readonly phoneInsetRowMinHeight: number;
  readonly phoneSheetHandleWidth: number;
  readonly phoneSheetHandleHeight: number;
  readonly phoneSheetTopRadius: number;
  readonly phoneLargeTitleSize: number;
  readonly phoneMinInputFontSize: number;
  readonly tabletRailWidth: number;
  readonly tabletMasterDetailBreakpoint: number;
  readonly tabletFormSheetWidth: number;
  readonly tabletSettingsSidebarWidth: number;
  readonly tabletTouchMinTarget: number;
  readonly tabletPopoverMaxWidth: number;
  readonly pcSidebarWidth: number;
  readonly pcSidebarCollapsedWidth: number;
  readonly pcSettingsSidebarWidth: number;
  readonly pcModalWidth: number;
  readonly pcCmdkWidth: number;
  readonly pcTitlebarHeight: number;
  readonly pcSystemButtonsInset: number;
}

const FORM_FACTORS_DATA: LuxFormFactorMetricsData = {
  phoneTabBarHeight: LuxFormFactorMetrics.phoneTabBarHeight,
  phoneTabIcon: LuxFormFactorMetrics.phoneTabIcon,
  phoneTabIconFrame: LuxFormFactorMetrics.phoneTabIconFrame,
  phoneTabLabelSize: LuxFormFactorMetrics.phoneTabLabelSize,
  phoneTabItemGap: LuxFormFactorMetrics.phoneTabItemGap,
  phoneInsetRowMinHeight: LuxFormFactorMetrics.phoneInsetRowMinHeight,
  phoneSheetHandleWidth: LuxFormFactorMetrics.phoneSheetHandleWidth,
  phoneSheetHandleHeight: LuxFormFactorMetrics.phoneSheetHandleHeight,
  phoneSheetTopRadius: LuxFormFactorMetrics.phoneSheetTopRadius,
  phoneLargeTitleSize: LuxFormFactorMetrics.phoneLargeTitleSize,
  phoneMinInputFontSize: LuxFormFactorMetrics.phoneMinInputFontSize,
  tabletRailWidth: LuxFormFactorMetrics.tabletRailWidth,
  tabletMasterDetailBreakpoint: LuxFormFactorMetrics.tabletMasterDetailBreakpoint,
  tabletFormSheetWidth: LuxFormFactorMetrics.tabletFormSheetWidth,
  tabletSettingsSidebarWidth: LuxFormFactorMetrics.tabletSettingsSidebarWidth,
  tabletTouchMinTarget: LuxFormFactorMetrics.tabletTouchMinTarget,
  tabletPopoverMaxWidth: LuxFormFactorMetrics.tabletPopoverMaxWidth,
  pcSidebarWidth: LuxFormFactorMetrics.pcSidebarWidth,
  pcSidebarCollapsedWidth: LuxFormFactorMetrics.pcSidebarCollapsedWidth,
  pcSettingsSidebarWidth: LuxFormFactorMetrics.pcSettingsSidebarWidth,
  pcModalWidth: LuxFormFactorMetrics.pcModalWidth,
  pcCmdkWidth: LuxFormFactorMetrics.pcCmdkWidth,
  pcTitlebarHeight: LuxFormFactorMetrics.pcTitlebarHeight,
  pcSystemButtonsInset: LuxFormFactorMetrics.pcSystemButtonsInset
};

export class LuxTokens {
  static readonly version: string = LUX_TOKENS_VERSION;
  static readonly FormFactors: LuxFormFactorMetricsData = FORM_FACTORS_DATA;
}

export class LuxMetrics {
  // Control heights (vp) derived from generated SSOT
  static readonly btnXsHeight: number = GenMetrics.buttonXsHeight;
  static readonly controlSmHeight: number = GenMetrics.buttonSmHeight;
  static readonly segHeight: number = GenMetrics.segmentHeight;
  static readonly segInnerHeight: number = 23;
  static readonly btnMdHeight: number = GenMetrics.buttonMdHeight;
  static readonly navItemHeight: number = GenMetrics.navItemHeight;
  static readonly liveCapsuleBtnHeight: number = GenMetrics.islandActionButtonHeight;
  static readonly touchMinHeight: number = GenFormFactors.phone.minTargetPx;
  static readonly bottomTabBarHeight: number = LuxFormFactorMetrics.phoneTabBarHeight;
  static readonly phoneTabItemGap: number = LuxFormFactorMetrics.phoneTabItemGap;
  static readonly phoneInsetRowMinHeight: number = LuxFormFactorMetrics.phoneInsetRowMinHeight;
  static readonly orbDiameter: number = GenMetrics.orbDiameter;

  // Switch geometry (vp)
  static readonly switchWidth: number = GenMetrics.switchWidth;
  static readonly switchHeight: number = GenMetrics.switchHeight;
  static readonly switchKnobSize: number = GenMetrics.switchKnob;
  static readonly switchPadding: number = GenMetrics.segmentPadding;
  static readonly switchSmWidth: number = GenMetrics.switchCompactWidth;
  static readonly switchSmHeight: number = GenMetrics.switchCompactHeight;
  static readonly switchSmKnobSize: number = GenMetrics.switchCompactKnob;

  // Sidebar & split layout widths (vp)
  static readonly sidebarExpandedWidth: number = GenMetrics.sidebarDefaultWidth;
  static readonly sidebarCollapsedWidth: number = GenMetrics.sidebarCollapsedWidth;
  static readonly sidebarMinWidth: number = GenMetrics.sidebarMinWidth;
  static readonly sidebarMaxWidth: number = GenMetrics.sidebarMaxWidth;
  static readonly sidebarCollapseThreshold: number = GenMetrics.sidebarCollapseThreshold;
  static readonly settingsSidebarDefaultWidth: number = GenMetrics.settingsSidebarDefaultWidth;
  static readonly settingsSidebarMinWidth: number = GenMetrics.settingsSidebarMinWidth;
  static readonly settingsSidebarMaxWidth: number = GenMetrics.settingsSidebarMaxWidth;
  static readonly resizerHitWidth: number = GenMetrics.resizerHitWidth;
  static readonly resizerMarginOffset: number = GenMetrics.resizerVisualOffset;

  // Adaptive breakpoints (vp)
  static readonly phoneMaxWidth: number = 600;
  static readonly foldableMaxWidth: number = LuxFormFactorMetrics.tabletMasterDetailBreakpoint;
  static readonly tabletMaxWidth: number = 1120;
  static readonly masterDetailBreakpoint: number = LuxFormFactorMetrics.tabletMasterDetailBreakpoint;
  static readonly contentMaxWidth: number = GenMetrics.contentMaxWidth;
  static readonly settingsMaxWidth: number = 720;
  static readonly dualListPaneWidth: number = 280;
  static readonly dualListMinWidth: number = 220;
  static readonly dualListMaxWidth: number = 380;

  // Overlays & containers (vp)
  static readonly modalSmWidth: number = GenMetrics.modalWidth;
  static readonly modalMdWidth: number = 520;
  static readonly tabletFormSheetWidth: number = LuxFormFactorMetrics.tabletFormSheetWidth;
  static readonly cmdkWidth: number = GenMetrics.cmdkWidth;
  static readonly mobileModalMaxWidth: number = 352;
  static readonly drawerWidth: number = GenMetrics.drawerMaxWidth;
  static readonly popMenuMinWidth: number = 168;
  static readonly popMenuMaxWidth: number = LuxFormFactorMetrics.tabletPopoverMaxWidth;
  static readonly popMenuMaxHeight: number = 300;
  static readonly popMenuArrowSize: number = 8;
  static readonly toastMaxWidth: number = GenMetrics.drawerMaxWidth;
  static readonly sheetHandleWidth: number = LuxFormFactorMetrics.phoneSheetHandleWidth;
  static readonly sheetHandleHeight: number = LuxFormFactorMetrics.phoneSheetHandleHeight;
  static readonly liveIslandWidth: number = GenMetrics.islandExpandedWidth;
  static readonly liveIslandControllingHeight: number = GenMetrics.islandExpandedControlHeight;
  static readonly liveIslandApprovalHeight: number = GenMetrics.islandExpandedApprovalHeight;

  // Hairlines & borders (vp)
  static readonly borderNone: number = GenMetrics.segmentThumbBorderWidth;
  static readonly hairlineWidth: number = GenMetrics.hairline2x;
  static readonly highContrastBorderWidth: number = GenMetrics.hcBorderWidth;
  static readonly segOuterBorderWidth: number = GenMetrics.segmentBorderWidth;
  static readonly segThumbBorderWidth: number = GenMetrics.segmentThumbBorderWidth;
  static readonly auraRingWidth: number = GenMetrics.maxNonHcBorderWidth;
  static readonly focusRingWidth: number = GenFormFactors.desktop.focusRingWidthPx;

  // Status dots & progress (vp)
  static readonly statusDotSize: number = GenMetrics.statusDotSize;
  static readonly statusDotLgSize: number = GenMetrics.statusDotMaxSize;
  static readonly approvalDotSize: number = GenMetrics.orbBadgeSize;
  static readonly progressBarHeight: number = GenMetrics.progressBarHeight;
  static readonly quotaRingSize: number = 16;
  static readonly sparklineHeight: number = 72;

  // Concentric radii (vp)
  static readonly radiusThumb: number = GenMetrics.segmentThumbRadius;
  static readonly radiusBtnXs: number = GenMetrics.buttonXsRadius;
  static readonly radiusControl: number = GenMetrics.buttonMdRadius;
  static readonly radiusSm: number = GenMetrics.radiusSm;
  static readonly radiusMd: number = GenMetrics.radiusMd;
  static readonly radiusLg: number = GenMetrics.radiusLg;
  static readonly radiusSheet: number = GenMetrics.radiusSheet;
  static readonly radiusIslandCompact: number = GenMetrics.islandCompactRadius;
  static readonly radiusIslandExpanded: number = GenMetrics.islandExpandedRadius;
  static readonly radiusCapsule: number = 999;

  // Spacing rhythm (vp)
  static readonly space0: number = 0;
  static readonly space1: number = GenMetrics.space1;
  static readonly space2: number = GenMetrics.space2;
  static readonly space3: number = GenMetrics.space3;
  static readonly space4: number = GenMetrics.space4;
  static readonly space5: number = GenMetrics.space5;
  static readonly space6: number = GenMetrics.space6;
  static readonly space8: number = GenMetrics.space8;
  static readonly segPadding: number = GenMetrics.segmentPadding;
  static readonly segGap: number = GenMetrics.segmentGap;
  static readonly btnXsPadX: number = GenMetrics.buttonXsPaddingX;
  static readonly btnSmPadX: number = GenMetrics.buttonSmPaddingX;
  static readonly btnMdPadX: number = GenMetrics.buttonMdPaddingX;
  static readonly popMenuPadding: number = 5;
  static readonly listRowMinHeight: number = 44;
  static readonly scanDiscoveredRowLimit: number = 3;
}

export class LuxTypography {
  static readonly displaySize: number = GenTypography.display.size;
  static readonly pageTitleSize: number = GenTypography.pageTitle.size;
  static readonly sectionTitleSize: number = GenTypography.sectionTitle.size;
  static readonly bodySize: number = GenTypography.body.size;
  static readonly navItemSize: number = GenTypography.navItem.size;
  static readonly btnMdSize: number = GenTypography.buttonMd.size;
  static readonly captionSize: number = GenTypography.caption.size;
  static readonly btnXsSize: number = GenTypography.buttonXs.size;
  static readonly microSize: number = GenTypography.micro.size;
  static readonly phoneTabLabelSize: number = LuxFormFactorMetrics.phoneTabLabelSize;

  static readonly lineHeightTight: number = 24;
  static readonly lineHeightSection: number = 22;
  static readonly lineHeightBody: number = 21;
  static readonly lineHeightCaption: number = 17;

  static readonly fontFamilySans: string = 'HarmonyOS Sans';
  static readonly fontFamilyMono: string = 'HarmonyOS Sans Mono';
  static readonly tabularNumsFeature: string = "'tnum' 1";
}

export class LuxIconMetrics {
  static readonly backIconSize: number = GenMetrics.backIconSize;
  static readonly settingsNavIconSize: number = GenMetrics.settingsIconSize;
  static readonly compactIconSize: number = GenMetrics.toolbarIconSize;
  static readonly navIconSize: number = GenMetrics.sidebarIconSize;
  static readonly phoneTabIconSize: number = LuxFormFactorMetrics.phoneTabIcon;
  static readonly collapsedThemeIconSize: number = GenMetrics.collapsedThemeIconSize;
  static readonly feedbackIconSize: number = GenMetrics.feedbackIconSize;
  static readonly orbBrandSize: number = GenMetrics.orbMarkSize;
  static readonly brandTileSize: number = 28;

  static readonly strokeFeedback: number = GenMetrics.feedbackIconStroke;
  static readonly strokeSettings: number = GenMetrics.settingsIconStroke;
  static readonly strokeBack: number = GenMetrics.backIconStroke;
  static readonly strokeDefault: number = GenMetrics.toolbarIconStroke;
  static readonly strokeNav: number = GenMetrics.sidebarIconStroke;

  static readonly viewBoxSize: number = 24;
  static readonly brandViewBoxSize: number = 512;
  static readonly flagViewBoxWidth: number = 24;
  static readonly flagViewBoxHeight: number = 16;
  static readonly flagCornerRadius: number = 2;
}

export class LuxMotion {
  static readonly targetRefreshHz: number = GenMotion.targetRefreshHz;
  static readonly durationInstantMs: number = GenMotion.instantMs;
  static readonly durationFastMs: number = GenMotion.fastMs;
  static readonly durationNormalMs: number = GenMotion.normalMs;
  static readonly durationSlowMs: number = GenMotion.slowMs;
  static readonly durationPageMs: number = GenMotion.pageMs;
  static readonly toastAutoDismissMs: number = 3200;

  // jvs Baize B5 380ms brand motion exact SSOT
  static readonly brandClickDurationMs: number = GenMotion.spiritJvs.durationMs;
  static readonly brandClickThrottleMs: number = GenMotion.spiritThrottleMs;
  static readonly brandManeDelayMs: number = GenMotion.spiritJvs.secondaryDelayMs;
  static readonly brandPhase1Ms: number = 129;
  static readonly brandPhase2Ms: number = 129;
  static readonly brandPhase3Ms: number = 122;
  static readonly brandBodyPivotX: number = GenMotion.spiritJvs.pivotPrimaryX;
  static readonly brandBodyPivotY: number = GenMotion.spiritJvs.pivotPrimaryY;
  static readonly brandManePivotX: number = GenMotion.spiritJvs.pivotSecondaryX;
  static readonly brandManePivotY: number = GenMotion.spiritJvs.pivotSecondaryY;
  static readonly brandBodyPeakRotateDeg: number = GenMotion.spiritJvs.primaryPeakDeg;
  static readonly brandBodyPeakTranslateY: number = -4.0;
  static readonly brandBodySettleRotateDeg: number = 1.0;
  static readonly brandBodySettleTranslateY: number = 0.5;
  static readonly brandManePeakRotateDeg: number = 6.5;
  static readonly brandManePeakScale: number = 1.025;
  static readonly brandManeSettleRotateDeg: number = -1.2;
  static readonly brandManeOpacity: number = 0.54;

  // 120Hz critically damped spring parameters
  static readonly springStiffness: number = GenMotion.spring120Hz.stiffness;
  static readonly springDamping: number = GenMotion.spring120Hz.damping;
  static readonly springMass: number = GenMotion.spring120Hz.mass;
  static readonly wakeOrbDurationMs: number = GenMotion.orbWakeMs;
  static readonly auraSpinDurationMs: number = GenMotion.orbWorkingSpinMs;
  static readonly approvalPulseDurationMs: number = GenMotion.orbApprovalBreathMs;
  static readonly reducedMotionDurationMs: number = GenMotion.reducedMs;
}

export class LuxZIndex {
  static readonly base: number = GenZIndex.base;
  static readonly sticky: number = GenZIndex.sticky;
  static readonly resizer: number = GenZIndex.resizer;
  static readonly sidebar: number = GenZIndex.sidebar;
  static readonly popover: number = GenZIndex.popover;
  static readonly drawer: number = GenZIndex.drawer;
  static readonly modal: number = GenZIndex.modal;
  static readonly toast: number = GenZIndex.toast;
  static readonly tooltip: number = GenZIndex.tooltip;
}
