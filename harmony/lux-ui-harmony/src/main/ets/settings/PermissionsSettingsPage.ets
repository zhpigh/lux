/**
 * PermissionsSettingsPage.ets — Universal Settings Template #4: System Permissions (v2.0 SSOT).
 *
 * - Zero cold-start system popups, zero hardcoded CJK, zero engineering jargon.
 * - Ungranted permissions are pinned at the top for immediate one-click repair.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxButton } from '../components/LuxButton';
import { LuxCard } from '../components/LuxCard';
import { LuxListRow } from '../components/LuxListRow';
import { LuxStatusDot } from '../components/LuxStatusDot';
import { luxUiText } from '../tokens/LuxHarmonyI18n';
import { isLuxLocaleRtl, LUX_LOCALE_CODE_KEY, luxStr } from '../tokens/LuxLocale';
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
    titleKey: 'cameraScan',
    descKey: 'cameraScanDesc',
    granted: false
  },
  {
    id: 'microphone',
    titleKey: 'microphone',
    descKey: 'microphoneDesc',
    granted: false
  },
  {
    id: 'floating_window',
    titleKey: 'floatingLiveWindow',
    descKey: 'floatingLiveWindowDesc',
    granted: true
  },
  {
    id: 'notifications',
    titleKey: 'systemNotifications',
    descKey: 'systemNotificationsDesc',
    granted: true
  }
];

@Component
export struct PermissionsSettingsPage {
  @Prop locale: string = 'zh-Hans';
  @Prop isPhone: boolean = false;
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @StorageProp(LUX_LOCALE_CODE_KEY) private appLocale: string = 'zh-Hans';
  @State permissions: LuxSystemPermissionEntry[] = DEFAULT_PERMISSIONS;
  onRequestPermission?: (permissionId: string) => void;
  onRefreshStatus?: () => void;

  private activeLocale(): string {
    return this.locale.length > 0 ? this.locale : this.appLocale;
  }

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
          Text(luxStr(this.activeLocale(), 'settingsPermissions'))
            .fontSize(LuxTypography.pageTitleSize)
            .fontWeight(FontWeight.Medium)
            .fontFamily(LuxTypography.fontFamilySans)
            .fontColor(this.palette.textPrimary)

          Row() {
            Text(luxStr(this.activeLocale(), 'settingsPermissionsSubtitle'))
              .fontSize(LuxTypography.captionSize)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textSecondary)
              .layoutWeight(1)
            LuxButton({
              label: luxUiText(this.activeLocale(), 'refreshStatus'),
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
          .direction(isLuxLocaleRtl(this.activeLocale()) ? Direction.Rtl : Direction.Ltr)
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
                title: entry.title !== undefined
                  ? entry.title
                  : luxUiText(this.activeLocale(), entry.titleKey),
                subtitle: entry.description !== undefined
                  ? entry.description
                  : luxUiText(this.activeLocale(), entry.descKey),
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
                    Text(luxStr(this.activeLocale(), 'permGranted'))
                      .fontSize(LuxTypography.captionSize)
                      .fontFamily(LuxTypography.fontFamilySans)
                      .fontColor(this.palette.textMuted)
                  } else {
                    LuxButton({
                      label: luxUiText(this.activeLocale(), 'openNow'),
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
            (entry: LuxSystemPermissionEntry) => `${entry.id}_${this.activeLocale()}_${entry.granted ? '1' : '0'}`
          )
        }
      }
      .width('100%')
      .constraintSize({ maxWidth: LuxMetrics.settingsMaxWidth })
      .padding(this.isPhone ? LuxMetrics.space4 : LuxMetrics.space6)
      .alignItems(HorizontalAlign.Start)
    }
    .align(Alignment.TopStart)
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }
}
