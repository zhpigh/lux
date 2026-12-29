/**
 * LuxTable.ets — Structured Monochrome Data Table with Tabular-Nums & Hairlines.
 *
 * Designed for node lists, permission matrices, and telemetry tables with soft
 * hover/selection tints (never full-width inverted slabs).
 *
 * License: MIT OR Apache-2.0
 */

import { LUX_IS_RTL_KEY } from '../tokens/LuxLocale';
import {
  LUX_DARK_PALETTE,
  LuxColorPalette,
  LuxHarmonyOptics,
  LuxMetrics,
  LuxTypography
} from '../tokens/LuxTokens';

export interface LuxTableColumn {
  readonly id: string;
  readonly header: string;
  readonly weight?: number;
  readonly mono?: boolean;
  readonly alignEnd?: boolean;
}

export interface LuxTableRow {
  readonly id: string;
  readonly cells: readonly string[];
}

@Component
export struct LuxTable {
  @Prop columns: LuxTableColumn[] = [];
  @Prop rows: LuxTableRow[] = [];
  @Prop selectedRowId: string = '';
  @Prop palette: LuxColorPalette = LUX_DARK_PALETTE;
  @Prop hairlineWidth: number = LuxMetrics.hairlineWidth;
  @StorageProp(LUX_IS_RTL_KEY) private appIsRtl: boolean = false;
  onSelectRow?: (rowId: string) => void;

  @State private hoveredRowId: string = '';

  private cellValue(row: LuxTableRow, colIndex: number): string {
    return colIndex < row.cells.length ? row.cells[colIndex] : '';
  }

  build() {
    Column() {
      // Table header row
      Row({ space: LuxMetrics.space2 }) {
        ForEach(
          this.columns,
          (col: LuxTableColumn) => {
            Text(col.header)
              .fontSize(LuxTypography.microSize)
              .fontWeight(FontWeight.Medium)
              .fontFamily(LuxTypography.fontFamilySans)
              .fontColor(this.palette.textMuted)
              .textAlign(col.alignEnd === true ? TextAlign.End : TextAlign.Start)
              .layoutWeight(col.weight !== undefined ? col.weight : 1)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          },
          (col: LuxTableColumn) => `${col.id}_${col.header}`
        )
      }
      .width('100%')
      .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
      .height(LuxMetrics.btnMdHeight)
      .padding({ left: LuxMetrics.space3, right: LuxMetrics.space3 })
      .backgroundColor(this.palette.bgCard2)

      Row()
        .width('100%')
        .height(this.hairlineWidth)
        .backgroundColor(this.palette.border)

      ForEach(
        this.rows,
        (row: LuxTableRow, idx: number) => {
          Column() {
            Row({ space: LuxMetrics.space2 }) {
              ForEach(
                this.columns,
                (col: LuxTableColumn, colIdx: number) => {
                  Text(this.cellValue(row, colIdx))
                    .fontSize(LuxTypography.navItemSize)
                    .fontFamily(
                      col.mono === true
                        ? LuxTypography.fontFamilyMono
                        : LuxTypography.fontFamilySans
                    )
                    .fontFeature(LuxTypography.tabularNumsFeature)
                    .fontColor(colIdx === 0 ? this.palette.textPrimary : this.palette.textSecondary)
                    .textAlign(col.alignEnd === true ? TextAlign.End : TextAlign.Start)
                    .layoutWeight(col.weight !== undefined ? col.weight : 1)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                },
                (col: LuxTableColumn, colIdx: number) => `${row.id}_${col.id}_${this.cellValue(row, colIdx)}`
              )
            }
            .width('100%')
            .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
            .constraintSize({ minHeight: LuxMetrics.navItemHeight })
            .padding({
              top: LuxMetrics.space2,
              bottom: LuxMetrics.space2,
              left: LuxMetrics.space3,
              right: LuxMetrics.space3
            })
            .backgroundColor(
              row.id === this.selectedRowId
                ? this.palette.navActive
                : (row.id === this.hoveredRowId ? this.palette.navHover : this.palette.transparent)
            )
            .onHover((hovering: boolean) => {
              this.hoveredRowId = hovering ? row.id : '';
            })
            .onClick(() => {
              if (this.onSelectRow) {
                this.onSelectRow(row.id);
              }
            })

            if (idx < this.rows.length - 1) {
              Row()
                .width('100%')
                .height(this.hairlineWidth)
                .backgroundColor(this.palette.border)
            }
          }
          .width('100%')
        },
        (row: LuxTableRow) => `${row.id}_${row.cells.join('|')}`
      )
    }
    .width('100%')
    .direction(this.appIsRtl ? Direction.Rtl : Direction.Ltr)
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
