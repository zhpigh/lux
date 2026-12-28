/**
 * LuxBrandMotion.ets — Official jvs Baize B5 380ms Click Motion & 6-State Orb.
 *
 * Strictly preserves the official 2-path SVG geometry from assets/logos/jvs/mark-mono.svg
 * on a 512x512 viewBox:
 * - Total duration: 380ms, cubic-bezier(0.22, 1, 0.36, 1), throttle 1200ms.
 * - Layer 1 (Body + Antlers, pivot 242,278): 34% rotate(-4deg) translateY(-4) -> 68% rotate(+1deg) translateY(+0.5) -> 0.
 * - Layer 2 (Titanium Silver Mane, opacity 0.54, pivot 204,262, delay 30ms): 36% rotate(+6.5deg) scale(1.025) -> 72% rotate(-1.2deg) -> 0.
 * - Idle state: 0% background CPU, respects reducedMotion.
 *
 * License: MIT OR Apache-2.0
 */

import curves from '@ohos.curves';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxIconMetrics,
  LuxMetrics,
  LuxMotion
} from '../tokens/LuxTokens';

// Exact official 2-path geometry from assets/logos/jvs/mark-mono.svg (viewBox 0 0 512 512)
export const LUX_JVS_MANE_PATH: string =
  'M202.5 190C194.8 201.4 183.9 211.2 177.7 224.1C160.2 260.2 166.9 302.5 195.3 330.4C220.6 355.1 259.8 366.5 272.7 402.6C275.3 409.3 276.6 416.5 275.8 423.2C266.5 407.8 255.1 396.4 239.1 387.6C218 376.3 193.2 371.6 174.6 355.7C164.3 346.9 159.7 335 154.5 323.1C149.7 331.4 148.4 339.1 148.3 348.4C134.4 331.4 132.8 303 139.3 282.4C142.4 272.6 146.8 263.3 151.9 254C144.5 256.6 139 260.7 133.4 266.2C135.2 230.8 170.5 199.3 202.5 190Z';

export const LUX_JVS_BODY_PATH: string =
  'M165.9 83.7C171.5 94 176.7 107.5 187 117.3C197.3 126.5 210.8 130.7 224.2 132.2C220.2 121.4 217.8 109 223.7 98.7C228.3 110 231.4 120.4 238.6 127.1C248.9 136.9 263.9 140 274.7 149.8C280.9 155.4 284 163.7 290.2 168.9C301.1 177.1 316.5 181.8 324.8 192.1C329.9 198.8 330.5 207.6 336.1 215.3C344.4 225.6 357.3 233.9 370.2 243.2C373.3 245.5 373.8 249.7 372.3 253.8C368.6 263.3 361.4 272.1 352.1 276.2C344.9 279.3 337.2 278.8 329.9 272.6C321.7 265.4 312.4 260.2 300.5 258.1C280.9 255 263.4 261.7 260.3 277.2C257.2 295.8 283 309.2 298 326.2C316 347.4 319.6 375.8 307.8 401.6C303.8 410 298.7 418.1 291.8 423.8C289 403.8 284 386.3 270.6 370.8C244 340.2 198.6 329.3 185 287.2C179 266.9 181.9 240.6 196.8 217.9C204.8 205.7 215.1 197.8 226.2 190C216.1 181.8 208.9 172.7 207.1 159.6C221.1 161.6 240.2 165.5 260.1 177.1C258 165.8 250.5 159.3 240.5 154.4C229.5 149.3 216.4 147.2 204.6 142.8C186 135.8 170.5 124 165.1 105.4C162.9 97.1 163.1 89.1 165.9 83.7ZM280.4 199.5C291.2 197.2 306.2 201.2 317.6 213.8C308.3 215.8 296.9 215 289.7 211.2C285.1 208.6 282.2 203.9 280.4 199.5Z';

export type LuxOrbState =
  | 'idle'
  | 'wake'
  | 'listening'
  | 'working'
  | 'replying'
  | 'approval';

@Component
export struct LuxBrandMotion {
  @Prop brandSize: number = LuxIconMetrics.brandTileSize;
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop reducedMotion: boolean = false;
  @Prop orbState: LuxOrbState = 'idle';
  @Prop triggerTick: number = 0;
  onBrandClick?: () => void;

  @State private bodyRotate: number = 0;
  @State private bodyTranslateY: number = 0;
  @State private maneRotate: number = 0;
  @State private maneScale: number = 1;
  private lastPlayedAt: number = 0;
  private timers: number[] = [];

  aboutToDisappear(): void {
    this.clearPendingTimers();
  }

  private clearPendingTimers(): void {
    for (let i = 0; i < this.timers.length; i++) {
      clearTimeout(this.timers[i]);
    }
    this.timers = [];
  }

  public playOnce(): void {
    if (this.reducedMotion) {
      return;
    }
    const now: number = Date.now();
    if (now - this.lastPlayedAt < LuxMotion.brandClickThrottleMs) {
      return;
    }
    this.lastPlayedAt = now;
    this.clearPendingTimers();

    const scaleRatio: number = this.brandSize / LuxIconMetrics.brandViewBoxSize;
    const brandCurve = curves.cubicBezierCurve(0.22, 1, 0.36, 1);

    // Phase 1: 0% -> 34% (Body lift & tilt)
    animateTo({ duration: LuxMotion.brandPhase1Ms, curve: brandCurve }, () => {
      this.bodyRotate = LuxMotion.brandBodyPeakRotateDeg;
      this.bodyTranslateY = LuxMotion.brandBodyPeakTranslateY * scaleRatio;
    });

    // Layer 2 delayed 30ms: mane sway + scale
    this.timers.push(setTimeout(() => {
      animateTo({ duration: LuxMotion.brandPhase1Ms, curve: brandCurve }, () => {
        this.maneRotate = LuxMotion.brandManePeakRotateDeg;
        this.maneScale = LuxMotion.brandManePeakScale;
      });
    }, LuxMotion.brandManeDelayMs));

    // Phase 2: 34% -> 68% (Micro counter-settle)
    this.timers.push(setTimeout(() => {
      animateTo({ duration: LuxMotion.brandPhase2Ms, curve: brandCurve }, () => {
        this.bodyRotate = LuxMotion.brandBodySettleRotateDeg;
        this.bodyTranslateY = LuxMotion.brandBodySettleTranslateY * scaleRatio;
        this.maneRotate = LuxMotion.brandManeSettleRotateDeg;
        this.maneScale = 1;
      });
    }, LuxMotion.brandPhase1Ms));

    // Phase 3: 68% -> 100% (Return to exact static official frame, 0% idle CPU)
    this.timers.push(setTimeout(() => {
      animateTo({ duration: LuxMotion.brandPhase3Ms, curve: brandCurve }, () => {
        this.bodyRotate = 0;
        this.bodyTranslateY = 0;
        this.maneRotate = 0;
        this.maneScale = 1;
      });
    }, LuxMotion.brandPhase1Ms + LuxMotion.brandPhase2Ms));
  }

  private resolveOrbRingColor(): string {
    if (this.orbState === 'listening') {
      return this.palette.statusBlue;
    }
    if (this.orbState === 'replying') {
      return this.palette.statusGreen;
    }
    if (this.orbState === 'approval') {
      return this.palette.statusYellow;
    }
    if (this.orbState === 'working') {
      return this.palette.borderStrong;
    }
    return this.palette.transparent;
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      // Layer 2: Titanium silver flowing mane (pivot 204, 262)
      Shape() {
        Path()
          .commands(LUX_JVS_MANE_PATH)
          .fill(this.palette.textPrimary)
          .fillOpacity(LuxMotion.brandManeOpacity)
      }
      .viewPort({
        x: 0,
        y: 0,
        width: LuxIconMetrics.brandViewBoxSize,
        height: LuxIconMetrics.brandViewBoxSize
      })
      .width(this.brandSize)
      .height(this.brandSize)
      .rotate({
        angle: this.maneRotate,
        centerX: this.brandSize * (LuxMotion.brandManePivotX / LuxIconMetrics.brandViewBoxSize),
        centerY: this.brandSize * (LuxMotion.brandManePivotY / LuxIconMetrics.brandViewBoxSize)
      })
      .scale({ x: this.maneScale, y: this.maneScale })

      // Layer 1: Baize body + bifurcated antlers (pivot 242, 278)
      Shape() {
        Path()
          .commands(LUX_JVS_BODY_PATH)
          .fill(this.palette.textPrimary)
      }
      .viewPort({
        x: 0,
        y: 0,
        width: LuxIconMetrics.brandViewBoxSize,
        height: LuxIconMetrics.brandViewBoxSize
      })
      .width(this.brandSize)
      .height(this.brandSize)
      .translate({ x: 0, y: this.bodyTranslateY })
      .rotate({
        angle: this.bodyRotate,
        centerX: this.brandSize * (LuxMotion.brandBodyPivotX / LuxIconMetrics.brandViewBoxSize),
        centerY: this.brandSize * (LuxMotion.brandBodyPivotY / LuxIconMetrics.brandViewBoxSize)
      })
    }
    .width(this.brandSize)
    .height(this.brandSize)
    .border({
      width: this.orbState === 'idle' ? LuxMetrics.borderNone : LuxMetrics.auraRingWidth,
      color: this.resolveOrbRingColor(),
      radius: LuxMetrics.radiusCapsule
    })
    .onClick(() => {
      this.playOnce();
      if (this.onBrandClick) {
        this.onBrandClick();
      }
    })
  }
}
