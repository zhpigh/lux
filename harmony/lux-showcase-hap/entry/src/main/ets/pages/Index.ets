/**
 * Index.ets — Root Stage Page mounting @lux-ui/harmony LuxShowcasePage.
 *
 * License: MIT OR Apache-2.0
 */

import { LuxShowcasePage } from '@lux-ui/harmony';

@Entry
@Component
struct Index {
  build() {
    Column() {
      LuxShowcasePage()
    }
    .width('100%')
    .height('100%')
  }
}
