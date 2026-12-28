/**
 * ScanKitSlot.ets — HarmonyOS @kit.ScanKit Native QR/Barcode Slot (flx / mgo / neo).
 *
 * Pairs native HarmonyOS Scan Kit invocation with a universal auto-detect input bar
 * and a discovered-devices list strictly capped at 3 visible rows (per SSOT).
 *
 * License: MIT OR Apache-2.0
 */

import { LuxButton } from '../components/LuxButton';
import { LuxCard } from '../components/LuxCard';
import { LuxListRow } from '../components/LuxListRow';
import { LuxStatusDot } from '../components/LuxStatusDot';
import { LuxTextInput } from '../components/LuxTextInput';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';
import { LuxDiscoveredDevice } from './LuxSlotTypes';

const DEFAULT_DISCOVERED: LuxDiscoveredDevice[] = [
  { id: 'dev-1', name: 'MatePad Pro 13.2', endpointHint: '局域网已发现 · 2 ms', online: true },
  { id: 'dev-2', name: 'MateBook X Pro', endpointHint: '局域网已发现 · 3 ms', online: true },
  { id: 'dev-3', name: 'Studio Mac Mini', endpointHint: '已配对 · 待命', online: false }
];

@Component
export struct ScanKitSlot {
  @Prop title: string = '扫码或粘贴配置';
  @Prop devices: LuxDiscoveredDevice[] = DEFAULT_DISCOVERED;
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  onInvokeScanKit?: () => void;
  onSubmitPayload?: (payload: string) => void;
  onConnectDevice?: (deviceId: string) => void;

  @State private inputPayload: string = '';

  private visibleDevices(): LuxDiscoveredDevice[] {
    return this.devices.slice(0, LuxMetrics.scanDiscoveredRowLimit);
  }

  build() {
    LuxCard({
      palette: this.palette,
      hairlineWidth: this.hairlineWidth,
      cardPadding: LuxMetrics.space4
    }) {
      Column({ space: LuxMetrics.space3 }) {
        Row({ space: LuxMetrics.space2 }) {
          Text(this.title)
            .fontSize(LuxTypography.sectionTitleSize)
            .fontWeight(FontWeight.Medium)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textPrimary)
            .layoutWeight(1)

          LuxButton({
            label: '原生扫码',
            icon: 'scan',
            variant: 'primary',
            buttonSize: 'sm',
            palette: this.palette,
            onAction: () => {
              if (this.onInvokeScanKit) {
                this.onInvokeScanKit();
              }
            }
          })
        }
        .width('100%')

        Row({ space: LuxMetrics.space2 }) {
          Column() {
            LuxTextInput({
              value: this.inputPayload,
              placeholder: '自动识别订阅链接、配对码或节点地址',
              palette: this.palette,
              hairlineWidth: this.hairlineWidth,
              onValueChange: (val: string) => {
                this.inputPayload = val;
              },
              onSubmitValue: (val: string) => {
                if (this.onSubmitPayload && val.trim().length > 0) {
                  this.onSubmitPayload(val.trim());
                }
              }
            })
          }
          .layoutWeight(1)

          LuxButton({
            label: '识别添加',
            variant: 'secondary',
            buttonSize: 'md',
            palette: this.palette,
            hairlineWidth: this.hairlineWidth,
            disabled: this.inputPayload.trim().length === 0,
            onAction: () => {
              if (this.onSubmitPayload) {
                this.onSubmitPayload(this.inputPayload.trim());
              }
            }
          })
        }
        .width('100%')

        // Discovered devices list (capped at 3 visible rows per SSOT)
        Column({ space: LuxMetrics.space1 }) {
          Text('附近已发现设备')
            .fontSize(LuxTypography.captionSize)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textMuted)

          ForEach(
            this.visibleDevices(),
            (dev: LuxDiscoveredDevice, idx: number) => {
              LuxListRow({
                title: dev.name,
                subtitle: dev.endpointHint,
                showDivider: idx < this.visibleDevices().length - 1,
                palette: this.palette,
                hairlineWidth: this.hairlineWidth
              }) {
                Row({ space: LuxMetrics.space2 }) {
                  LuxStatusDot({
                    tone: dev.online ? 'success' : 'muted',
                    palette: this.palette
                  })
                  LuxButton({
                    label: '连接',
                    variant: 'secondary',
                    buttonSize: 'xs',
                    palette: this.palette,
                    hairlineWidth: this.hairlineWidth,
                    onAction: () => {
                      if (this.onConnectDevice) {
                        this.onConnectDevice(dev.id);
                      }
                    }
                  })
                }
              }
            },
            (dev: LuxDiscoveredDevice) => dev.id
          )
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
    }
  }
}
