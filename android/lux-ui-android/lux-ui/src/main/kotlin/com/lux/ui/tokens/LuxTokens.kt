// SPDX-License-Identifier: MIT OR Apache-2.0
package com.lux.ui.tokens

/**
 * Layer 0 Single Source of Truth (SSOT) for lux-ui Android.
 *
 * Aligns 100% with lux-tokens.json, jvs-global-visual-standard.md,
 * unified-component-metrics-ssot.md, and jvs-motion-orb-dynamic-island.md.
 * Zero Material You purple/blue surface wash; pure neutral R=G=B dark steps.
 * Every Lux component MUST read colors, radii, spacing, typography, icons,
 * and 120Hz motion values exclusively from this token layer.
 */
object LuxTokens {

    object Dark {
        const val BG_CANVAS: Long = 0xFF0A0A0AL
        const val BG_CANVAS_GROUPED: Long = 0xFF0A0A0AL
        const val BG_SIDEBAR: Long = 0xFF111111L
        const val BG_CARD: Long = 0xFF161616L
        const val BG_CARD_2: Long = 0xFF1F1F1FL
        const val BG_BTN_HOVER: Long = 0xFF2A2A2AL
        const val BG_TRACK: Long = 0xFF0E0E0EL
        const val BG_ELEVATED: Long = 0xFF222224L
        const val SEG_THUMB: Long = 0xFF2A2A2AL

        const val TEXT_PRIMARY: Long = 0xFFF5F5F5L
        const val TEXT_SECONDARY: Long = 0xFFB5B5B5L
        const val TEXT_MUTED: Long = 0xFF888888L
        const val TEXT_DISABLED: Long = 0xFF555555L

        const val BORDER: Long = 0x1CFFFFFFL
        const val BORDER_STRONG: Long = 0x2BFFFFFFL
        const val SEG_TRACK_BORDER: Long = 0x14FFFFFFL
        const val CARD_CATCHLIGHT: Long = 0x0FFFFFFFL
        const val SEG_THUMB_CATCHLIGHT: Long = 0x1AFFFFFFL

        const val NAV_HOVER: Long = 0x0FFFFFFFL
        const val NAV_ACTIVE: Long = 0x1CFFFFFFL

        const val SWITCH_OFF_TRACK: Long = 0x38FFFFFFL
        const val SWITCH_OFF_KNOB: Long = 0xFF9A9A9AL

        const val PILL_ACTIVE: Long = 0xFFF5F5F5L
        const val PILL_ACTIVE_TEXT: Long = 0xFF0A0A0AL

        const val SCRIM: Long = 0x94000000L
        const val SHADOW_SUBTLE: Long = 0x47000000L

        const val STATUS_SUCCESS: Long = 0xFF30D158L
        const val STATUS_INFO: Long = 0xFF64D2FFL
        const val STATUS_WARNING: Long = 0xFFFFD60AL
        const val STATUS_DANGER: Long = 0xFFFF453AL

        const val STATUS_SUCCESS_SOFT: Long = 0x2430D158L
        const val STATUS_INFO_SOFT: Long = 0x2464D2FFL
        const val STATUS_WARNING_SOFT: Long = 0x26FFD60AL
        const val STATUS_DANGER_SOFT: Long = 0x33FF453AL

        const val OLED_BLACK: Long = 0xFF000000L
        const val ORB_BG: Long = 0xFF141416L
        const val ORB_BORDER: Long = 0x24FFFFFFL
        const val ISLAND_TEXT_PRIMARY: Long = 0xFFFFFFFFL
        const val ISLAND_TEXT_SECONDARY: Long = 0xADFFFFFFL
        const val ISLAND_TEXT_MUTED: Long = 0x73FFFFFFL
    }

    object Light {
        const val BG_CANVAS: Long = 0xFFFAFAFBL
        const val BG_CANVAS_GROUPED: Long = 0xFFF7F7F9L
        const val BG_SIDEBAR: Long = 0xFFF6F7F9L
        const val BG_CARD: Long = 0xFFFFFFFFL
        const val BG_CARD_2: Long = 0xFFF4F5F8L
        const val BG_BTN_HOVER: Long = 0xFFECEEF2L
        const val BG_TRACK: Long = 0xFFECEEF2L
        const val BG_ELEVATED: Long = 0xFFFFFFFFL
        const val SEG_THUMB: Long = 0xFFFFFFFFL

        const val TEXT_PRIMARY: Long = 0xFF0F1115L
        const val TEXT_SECONDARY: Long = 0xFF454B54L
        const val TEXT_MUTED: Long = 0xFF68707CL
        const val TEXT_DISABLED: Long = 0xFFA0A8B4L

        const val BORDER: Long = 0x180F172AL
        const val BORDER_STRONG: Long = 0x250F172AL
        const val SEG_TRACK_BORDER: Long = 0x120F172AL
        const val CARD_CATCHLIGHT: Long = 0x00000000L
        const val SEG_THUMB_CATCHLIGHT: Long = 0x00000000L

        const val NAV_HOVER: Long = 0x0B0F172AL
        const val NAV_ACTIVE: Long = 0x140F172AL

        const val SWITCH_OFF_TRACK: Long = 0x2E0F172AL
        const val SWITCH_OFF_KNOB: Long = 0xFFFFFFFFL

        const val PILL_ACTIVE: Long = 0xFF111318L
        const val PILL_ACTIVE_TEXT: Long = 0xFFFFFFFFL

        const val SCRIM: Long = 0x470F172AL
        const val SHADOW_SUBTLE: Long = 0x0C0F172AL

        const val STATUS_SUCCESS: Long = 0xFF248A3DL
        const val STATUS_INFO: Long = 0xFF0071E3L
        const val STATUS_WARNING: Long = 0xFFB25000L
        const val STATUS_DANGER: Long = 0xFFD70015L

        const val STATUS_SUCCESS_SOFT: Long = 0x1A248A3DL
        const val STATUS_INFO_SOFT: Long = 0x1A0071E3L
        const val STATUS_WARNING_SOFT: Long = 0x1FB25000L
        const val STATUS_DANGER_SOFT: Long = 0x1AD70015L

        const val OLED_BLACK: Long = 0xFF000000L
        const val ORB_BG: Long = 0xFFFFFFFFL
        const val ORB_BORDER: Long = 0x1A0F172AL
        const val ISLAND_TEXT_PRIMARY: Long = 0xFFFFFFFFL
        const val ISLAND_TEXT_SECONDARY: Long = 0xADFFFFFFL
        const val ISLAND_TEXT_MUTED: Long = 0x73FFFFFFL
    }

    object Shared {
        const val TRANSPARENT: Long = 0x00000000L
        const val RESIZER_IDLE: Long = 0x00000000L
        const val RESIZER_HOVER: Long = 0x2E808080L
        const val RESIZER_ACTIVE: Long = 0x47808080L
        const val PRESS_OVERLAY_DARK: Long = 0x14FFFFFFL
        const val PRESS_OVERLAY_LIGHT: Long = 0x0F0F172AL
        const val DANGER_ON_SOLID: Long = 0xFFFFFFFFL
    }

    object Border {
        const val HAIRLINE_DP: Float = 0.5f
        const val ZERO_DP: Float = 0f
        const val FOCUS_RING_DP: Float = 1.5f
        const val ORB_RING_DP: Float = 1.5f
        const val SCAN_CORNER_DP: Float = 2f
    }

    object Heights {
        const val BUTTON_XS_DP: Float = 24f
        const val BUTTON_SM_DP: Float = 28f
        const val TOOLBAR_DP: Float = 28f
        const val SEGMENT_DP: Float = 28f
        const val BUTTON_MD_DP: Float = 32f
        const val NAV_ITEM_DP: Float = 36f
        const val ISLAND_CAPSULE_DP: Float = 38f
        const val INPUT_COMPACT_DP: Float = 32f
        const val INPUT_MOBILE_DP: Float = 44f
        const val LOG_ROW_DP: Float = 54f
        const val TOP_BAR_DP: Float = 52f
        const val TAB_BAR_DP: Float = 56f
        const val TOAST_DP: Float = 44f
        const val BADGE_TTL_DP: Float = 22f
        const val PROGRESS_THIN_DP: Float = 2f
        const val PROGRESS_BAR_DP: Float = 4f
        const val ORB_DIAMETER_DP: Float = 48f
        const val IME_BAR_DP: Float = 42f
        const val IME_GUIDE_DP: Float = 40f
        const val SHEET_HANDLE_W_DP: Float = 36f
        const val SHEET_HANDLE_H_DP: Float = 4f
        const val SPARKLINE_MIN_DP: Float = 72f
        const val MIRROR_MIN_DP: Float = 200f
        const val SCANNER_MIN_DP: Float = 220f
        const val SEN_HOST_MIN_DP: Float = 180f
    }

    object Sidebar {
        const val TABLET_BREAKPOINT_DP: Float = 600f
        const val THREE_PANE_BREAKPOINT_DP: Float = 840f
        const val EXPANDED_DEFAULT_DP: Float = 156f
        const val EXPANDED_MIN_DP: Float = 118f
        const val EXPANDED_MAX_DP: Float = 240f
        const val COLLAPSE_SNAP_DP: Float = 96f
        const val COLLAPSED_DP: Float = 72f

        const val SETTINGS_DEFAULT_DP: Float = 184f
        const val SETTINGS_MIN_DP: Float = 156f
        const val SETTINGS_MAX_DP: Float = 260f

        const val RESIZER_HIT_DP: Float = 6f
        const val RESIZER_VISUAL_DP: Float = 2f
        const val MAX_CONTENT_WIDTH_DP: Float = 820f
    }

    object Switch {
        const val STD_WIDTH_DP: Float = 36f
        const val STD_HEIGHT_DP: Float = 20f
        const val STD_KNOB_DP: Float = 16f
        const val COMPACT_WIDTH_DP: Float = 28f
        const val COMPACT_HEIGHT_DP: Float = 16f
        const val COMPACT_KNOB_DP: Float = 12f
        const val KNOB_INSET_DP: Float = 2f
    }

    object Radii {
        const val NONE_DP: Float = 0f
        const val SEG_THUMB_DP: Float = 5f
        const val XS_DP: Float = 6f
        const val CONTROL_DP: Float = 7f
        const val SM_DP: Float = 8f
        const val TOAST_DP: Float = 10f
        const val MD_DP: Float = 12f
        const val LG_DP: Float = 16f
        const val ISLAND_COMPACT_DP: Float = 18f
        const val SHEET_DP: Float = 20f
        const val ISLAND_EXPANDED_DP: Float = 44f
        const val PILL_DP: Float = 999f
    }

    object Spacing {
        const val ZERO_DP: Float = 0f
        const val XXS_DP: Float = 2f
        const val XS_DP: Float = 4f
        const val S1_DP: Float = 4f
        const val S1_5_DP: Float = 6f
        const val S2_DP: Float = 8f
        const val S2_5_DP: Float = 10f
        const val S3_DP: Float = 12f
        const val S4_DP: Float = 16f
        const val S5_DP: Float = 20f
        const val S6_DP: Float = 24f
        const val S8_DP: Float = 32f
        const val SEG_PAD_DP: Float = 2f
        const val SEG_GAP_DP: Float = 2f
        const val MODAL_MAX_WIDTH_DP: Float = 460f
        const val POP_MENU_MIN_WIDTH_DP: Float = 180f
        const val POP_MENU_MAX_WIDTH_DP: Float = 280f
        const val ACTION_BTN_WIDTH_DP: Float = 78f
        const val BADGE_ACTOR_WIDTH_DP: Float = 44f
        const val CARD_ELEVATION_LIGHT_DP: Float = 1f
        const val OVERLAY_ELEVATION_DP: Float = 12f
        const val STATUS_DOT_DP: Float = 6f
        const val STATUS_DOT_LG_DP: Float = 7f
        const val STATUS_DOT_ORB_DP: Float = 8f
        const val MODAL_OFFSET_TOP_FRACTION: Float = 0.18f
    }

    object Typography {
        const val DISPLAY_SP: Float = 28f
        const val PAGE_TITLE_SP: Float = 20f
        const val SECTION_TITLE_SP: Float = 16f
        const val BODY_SP: Float = 14f
        const val BODY_COMPACT_SP: Float = 13f
        const val BUTTON_MD_SP: Float = 12.5f
        const val CAPTION_SP: Float = 12f
        const val BUTTON_XS_SP: Float = 11.5f
        const val MICRO_SP: Float = 11f
        const val MIN_FLOOR_SP: Float = 11f

        const val DISPLAY_LINE_SP: Float = 34f
        const val PAGE_TITLE_LINE_SP: Float = 26f
        const val SECTION_TITLE_LINE_SP: Float = 22f
        const val BODY_LINE_SP: Float = 21f
        const val BODY_COMPACT_LINE_SP: Float = 19f
        const val CAPTION_LINE_SP: Float = 17f
        const val MICRO_LINE_SP: Float = 15f

        const val TABULAR_NUMS_FEATURE: String = "tnum"
    }

    object Icons {
        const val MICRO_DP: Float = 12f
        const val COMPACT_DP: Float = 14f
        const val BACK_DP: Float = 15f
        const val SETTINGS_DP: Float = 16f
        const val COLLAPSED_THEME_DP: Float = 17f
        const val NAV_DP: Float = 18f
        const val FEEDBACK_DP: Float = 19f
        const val ORB_MARK_DP: Float = 24f
        const val BRAND_LARGE_DP: Float = 48f

        const val STROKE_UI_DP: Float = 1.6f
        const val STROKE_SETTINGS_DP: Float = 1.45f
        const val STROKE_FEEDBACK_DP: Float = 1.3f
        const val STROKE_BACK_DP: Float = 1.5f
    }

    object Motion {
        const val INSTANT_MS: Int = 90
        const val FAST_MS: Int = 150
        const val NORMAL_MS: Int = 200
        const val SLOW_MS: Int = 260
        const val PAGE_MS: Int = 320
        const val BRAND_MOTION_MS: Int = 380
        const val BRAND_THROTTLE_MS: Long = 1200L
        const val ORB_WAKE_MS: Int = 420
        const val ORB_REPLY_FLASH_MS: Int = 480
        const val ORB_WORKING_MS: Int = 1600
        const val ORB_APPROVAL_BREATHE_MS: Int = 2400
        const val UNDO_TOAST_MS: Long = 5000L
        const val DEADMAN_ROLLBACK_SEC: Int = 15
        const val R3_COOLDOWN_SEC: Int = 3
        const val REDUCED_MOTION_MAX_MS: Int = 60

        // 120Hz critically-damped crisp spring (no bouncy overshoot)
        const val SPRING_STIFFNESS: Float = 420f
        const val SPRING_DAMPING_RATIO: Float = 0.88f

        // Cubic-bezier control points
        const val EASE_OUT_X1: Float = 0.2f
        const val EASE_OUT_Y1: Float = 0.8f
        const val EASE_OUT_X2: Float = 0.2f
        const val EASE_OUT_Y2: Float = 1.0f

        const val BRAND_EASE_X1: Float = 0.22f
        const val BRAND_EASE_Y1: Float = 1.0f
        const val BRAND_EASE_X2: Float = 0.36f
        const val BRAND_EASE_Y2: Float = 1.0f
    }
}
