/**
 * PermissionsSettingsPage.ets — Universal Settings Template #4: System Permissions (系统权限).
 *
 * Follows sovereign.permissions.v1:
 * - Zero cold-start system popups, zero engineering jargon (no TCC/AX/handle words).
 * - Ungranted permissions are pinned at the top for immediate one-click repair.
 * - "刷新状态" aligned on the top-right header row of the permission list.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxButton } from '../components/LuxButton';
import { LuxCard } from '../components/LuxCard';
import { LuxListRow } from '../components/LuxListRow';
import { LuxStatusDot } from '../components/LuxStatusDot';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';
import { LuxSystemPermissionEntry } from './LuxSettingsTypes';

const DEFAULT_PERMISSIONS: LuxSystemPermissionEntry[] = [
  {
    id: 'camera_scan',
    title: '相机与扫码',
    description: '用于扫描设备二维码或快速配对，仅在扫码时调用。',
    granted: false
  },
  {
    id: 'microphone',
    title: '麦克风',
    description: '用于语音输入与实时语音唤醒，默认本地静默待命。',
    granted: false
  },
  {
    id: 'floating_window',
    title: '悬浮窗与实况窗',
    description: '用于展示实时控机状态与一键人工接管胶囊。',
    granted: true
  },
  {
    id: 'notifications',
    title: '系统通知',
    description: '仅在高敏操作需要你确认或任务出错时发送提醒。',
    granted: true
  }
];

@Component
export struct PermissionsSettingsPage {
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @State permissions: LuxSystemPermissionEntry[] = DEFAULT_PERMISSIONS;
  onRequestPermission?: (permissionId: string) => void;
  onRefreshStatus?: () => void;

  private sortedPermissions(): LuxSystemPermissionEntry[] {
    const ungranted: LuxSystemPermissionEntry[] = this.permissions.filter(
      (item: LuxSystemPermissionEntry) => !item.granted
    );
    const granted: LuxSystemPermissionEntry[] = this.permissions.filter(
      (item: LuxSystemPermissionEntry) => item.granted
    );
    return ungranted.concat(granted);
  }

  build() {
    Scroll() {
      Column({ space: LuxMetrics.space4 }) {
        Column({ space: LuxMetrics.space1 }) {
          Text('系统权限')
            .fontSize(LuxTypography.pageTitleSize)
            .fontWeight(FontWeight.Medium)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textPrimary)

          Row() {
            Text('仅在使用对应功能时引导开启，启动时不打扰。')
              .fontSize(LuxTypography.captionSize)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textSecondary)
              .layoutWeight(1)
            LuxButton({
              label: '刷新状态',
              icon: 'refresh',
              variant: 'secondary',
              buttonSize: 'xs',
              palette: this.palette,
              hairlineWidth: this.hairlineWidth,
              onAction: () => {
                if (this.onRefreshStatus) {
                  this.onRefreshStatus();
                }
              }
            })
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')

        LuxCard({
          palette: this.palette,
          hairlineWidth: this.hairlineWidth,
          cardPadding: LuxMetrics.space2
        }) {
          ForEach(
            this.sortedPermissions(),
            (entry: LuxSystemPermissionEntry, idx: number) => {
              LuxListRow({
                title: entry.title,
                subtitle: entry.description,
                showDivider: idx < this.permissions.length - 1,
                palette: this.palette,
                hairlineWidth: this.hairlineWidth
              }) {
                Row({ space: LuxMetrics.space2 }) {
                  LuxStatusDot({
                    tone: entry.granted ? 'success' : 'warning',
                    palette: this.palette
                  })
                  if (entry.granted) {
                    Text('已开启')
                      .fontSize(LuxTypography.captionSize)
                      .fontFamily(LuxTypography.fontFamilySans)
                      .fontColor(this.palette.textMuted)
                  } else {
                    LuxButton({
                      label: '去开启',
                      variant: 'secondary',
                      buttonSize: 'xs',
                      palette: this.palette,
                      hairlineWidth: this.hairlineWidth,
                      onAction: () => {
                        if (this.onRequestPermission) {
                          this.onRequestPermission(entry.id);
                        }
                      }
                    })
                  }
                }
                .alignItems(VerticalAlign.Center)
              }
            },
            (entry: LuxSystemPermissionEntry) => entry.id
          )
        }
      }
      .width('100%')
      .constraintSize({ maxWidth: LuxMetrics.settingsMaxWidth })
      .padding(LuxMetrics.space6)
      .alignItems(HorizontalAlign.Start)
    }
    .align(Alignment.TopStart)
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }
}
