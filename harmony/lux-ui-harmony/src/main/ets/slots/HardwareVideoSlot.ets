/**
 * HardwareVideoSlot.ets — HarmonyOS Native XComponent Hardware Video Stream Slot (mgo).
 *
 * Uses ArkUI XComponent (XComponentType.SURFACE) backed by native Surface ID
 * for hardware-decoded screen mirroring and remote device control.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxButton } from '../components/LuxButton';
import { LuxStatusDot } from '../components/LuxStatusDot';
import { luxUiText } from '../tokens/LuxHarmonyI18n';
import { LUX_LOCALE_CODE_KEY, luxBidiIsolateLtr } from '../tokens/LuxLocale';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxHarmonyOptics,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';

@Component
export struct HardwareVideoSlot {
  @Prop surfaceTag: string = 'mgo_hw_video_surface';
  @Prop libraryName: string = 'lux_video_native';
  @Prop deviceLabel: string = 'Mate 70 Pro · Mirror';
  @Prop fpsText: string = '120 fps';
  @Prop latencyText: string = '14 ms';
  @Prop connected: boolean = true;
  @Prop locale: string = 'zh-Hans';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @StorageProp(LUX_LOCALE_CODE_KEY) private appLocale: string = 'zh-Hans';
  onSurfaceReady?: (surfaceId: string) => void;
  onSurfaceDestroyed?: () => void;
  onDisconnect?: () => void;

  private xComponentController: XComponentController = new XComponentController();
  @State private boundSurfaceId: string = '';

  private activeLocale(): string {
    return this.locale.length > 0 ? this.locale : this.appLocale;
  }

  build() {
    Column() {
      Row({ space: LuxMetrics.space2 }) {
        LuxStatusDot({
          tone: this.connected ? 'success' : 'muted',
          palette: this.palette
        })
        Text(this.deviceLabel)
          .fontSize(LuxTypography.navItemSize)
          .fontWeight(FontWeight.Medium)
          .fontFamily(LuxTypography.fontFamilySans)
          .fontColor(this.palette.textPrimary)
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(luxBidiIsolateLtr(`${this.fpsText} · ${this.latencyText}`))
          .fontSize(LuxTypography.captionSize)
          .fontFamily(LuxTypography.fontFamilyMono)
          .fontFeature(LuxTypography.tabularNumsFeature)
          .fontColor(this.palette.textSecondary)

        if (this.onDisconnect) {
          LuxButton({
            label: luxUiText(this.activeLocale(), 'disconnect'),
            variant: 'secondary',
            buttonSize: 'xs',
            palette: this.palette,
            hairlineWidth: this.hairlineWidth,
            onAction: () => {
              if (this.onDisconnect) {
                this.onDisconnect();
              }
            }
          })
        }
      }
      .width('100%')
      .height(LuxMetrics.touchMinHeight)
      .padding({ left: LuxMetrics.space4, right: LuxMetrics.space3 })
      .backgroundColor(this.palette.bgCard)
      .border({
        width: { bottom: this.hairlineWidth },
        color: this.palette.border
      })

      Stack({ alignContent: Alignment.BottomEnd }) {
        XComponent({
          id: this.surfaceTag,
          type: XComponentType.SURFACE,
          libraryname: this.libraryName,
          controller: this.xComponentController
        })
          .width('100%')
          .height('100%')
          .onLoad(() => {
            const surfaceId: string = this.xComponentController.getXComponentSurfaceId();
            this.boundSurfaceId = surfaceId;
            if (this.onSurfaceReady) {
              this.onSurfaceReady(surfaceId);
            }
          })
          .onDestroy(() => {
            this.boundSurfaceId = '';
            if (this.onSurfaceDestroyed) {
              this.onSurfaceDestroyed();
            }
          })

        if (this.boundSurfaceId.length === 0) {
          Text(luxUiText(this.activeLocale(), 'hwVideoReady'))
            .fontSize(LuxTypography.captionSize)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textMuted)
            .padding(LuxMetrics.space3)
        }
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor(this.palette.oledBlack)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.palette.bgCard)
    .opacity(LuxHarmonyOptics.solidAlpha)
    .borderRadius(LuxMetrics.radiusMd)
    .clip(true)
    .border({
      width: this.hairlineWidth,
      color: this.palette.border,
      radius: LuxMetrics.radiusMd
    })
  }
}
