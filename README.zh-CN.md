<div align="center">

# Lux UI

**零 WebView、全平台官方原生 UI 框架**

光学级克制美学与平台原生渲染的融合 —— 唯一语义抽象层一次定义，零偏差自动编译至 Swift、C++20、Kotlin、ArkTS 与 GTK4。

[**English**](README.md) · [**简体中文**](README.zh-CN.md)

[![License: MIT OR Apache-2.0](https://img.shields.io/badge/license-MIT%20OR%20Apache--2.0-111318.svg)](LICENSE-MIT)
[![Zero WebView](https://img.shields.io/badge/webview-0-111318.svg)](#实测体积与验证结果)
[![Zero GPL/AGPL](https://img.shields.io/badge/GPL%2FAGPL-0-111318.svg)](#开源许可)
[![Platforms: 5](https://img.shields.io/badge/原生覆盖-Apple%20%C2%B7%20Win11%20%C2%B7%20Android%20%C2%B7%20HarmonyOS%20%C2%B7%20Linux-111318.svg)](#五端原生平台矩阵)

</div>

---

## 设计哲学

Lux UI 恪守一条极简工程红线：**每个操作系统都使用其官方第一方原生 UI 技术栈**，而**每一处色彩、发丝线、材质表面与弹簧物理曲线都来自唯一的语义真相源**。

- **零 WebView，零跨端虚拟机** —— 不依赖 Electron、Flutter 引擎、React Native 桥接、Slint 运行时或内嵌浏览器壳，待机零冗余开销。
- **高锐度光学标尺** —— 纯中性暗色主画布（`#0A0A0A`）、澄澈浅色画布（`#FAFAFB`）、强制 100% 实底浮层（`#222224` / `#FFFFFF`）、`0.5px` Retina 发丝线、WCAG AAA 高对比度色板与 120 Hz 临界阻尼弹簧物理。
- **零魔法数字门禁** —— 全系颜色、间距、圆角、线宽、字阶与动效曲线 100% 由 [`tokens/lux-tokens.json`](tokens/lux-tokens.json) 生成，由 0-Token 自动化 QA 门禁硬锁。
- **洁净室双开源许可** —— 100% `MIT OR Apache-2.0`，全仓零 GPL / AGPL 依赖。

---

## 五端原生平台矩阵

| 平台 | 官方原生技术栈 | 代码模块 | 核心特性 |
| :--- | :--- | :--- | :--- |
| **Apple**（macOS / iOS / iPadOS） | Swift 5.9 · AppKit + SwiftUI / UIKit + SwiftUI | [`apple/LuxUIApple`](apple/LuxUIApple) · [`apple/LuxUISuite`](apple/LuxUISuite) | `NSVisualEffectView(.sidebar)` 原生毛玻璃、可拖拽双侧栏、6 态悬浮球、灵动岛、7 大通用设置页 |
| **Windows 11** | C++20 · Win32 + WARP Direct2D + DirectWrite + `Windows.UI.Composition` Mica + **稳定 C ABI** | [`windows/lux-ui-win`](windows/lux-ui-win) · [`windows/lux-ui-win-suite`](windows/lux-ui-win-suite) | `PerMonitorV2` HiDPI、`CreateMutexW` 严格单实例、零分配渲染指令列表、面向 Rust / C++ 业务核的稳定 C ABI |
| **Android** | Kotlin · Jetpack Compose（去 Material 化） | [`android/lux-ui-android`](android/lux-ui-android) | 零 Material You 紫蓝染色、自适应手机 / 折叠屏 / 平板 `LuxShell`、纯中性系统栏、120 Hz 物理弹簧 |
| **HarmonyOS NEXT** | ArkTS · ArkUI Stage 模型（API 12+） | [`harmony/lux-ui-harmony`](harmony/lux-ui-harmony) | `@lux-ui/harmony` HAR 包、3.5× DPR 抗穿透保护、手机 / 折叠屏 / 平板 / PC 二合一四形态自适应 |
| **Linux** | 原生 GTK4 · C11 ABI | [`linux/lux-ui-linux`](linux/lux-ui-linux) | Token 驱动 GTK4 CSS 提供器、`GtkPaned` 双侧栏、`flock` + Unix Socket 单实例、StatusNotifierItem D-Bus 托盘 |

---

## Layer 0：唯一语义抽象层

[`tokens/lux-tokens.json`](tokens/lux-tokens.json) 是全平台的唯一视觉与几何真相源。**改一处、全平台生效**：执行确定性代码生成后，5 端原生常量与矢量图标路径零偏差同步更新。

```text
tokens/lux-tokens.json + tokens/icons-manifest.json
                        │
          python3 tools/codegen.py  （0-Token · 纯 Python 标准库 · 确定性幂等）
                        │
   ┌────────────────────┼────────────────────┬────────────────────┬────────────────────┐
   ▼                    ▼                    ▼                    ▼                    ▼
Swift                C++20                Kotlin               ArkTS              C11 + CSS
LuxTokens.swift      lux_tokens.hpp       LuxTokens.kt         LuxTokens.ets      lux_tokens.h/.css
```

### 6 档可扩展 `formFactors` 密度与交互矩阵

通过 [`tokens/lux-tokens.json`](tokens/lux-tokens.json) 中的 `formFactors` 矩阵，同一套视觉语言可无缝覆盖从手表表冠到客厅遥控器的全形态设备：

| 形态档位 | 输入模式 | 字号倍率 | 最小触控目标 | 间距倍率 | 圆角倍率 | 焦点环宽度 | 动效倍率（上限） | OLED 纯黑画布 |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `watch` | `crown` | `0.90×` | `44 px` | `0.75×` | `1.25×` | `2.0 px` | `0.70×`（`160 ms`） | 是（`#000000`） |
| `phone` | `touch` | `1.05×` | `44 px` | `1.00×` | `1.15×` | `2.0 px` | `1.00×`（`320 ms`） | 否 |
| `tablet` | `splitTouch` | `1.00×` | `40 px` | `1.05×` | `1.05×` | `2.0 px` | `1.00×`（`320 ms`） | 否 |
| `desktop` | `pointer` | `1.00×` | `28 px` | `1.00×` | `1.00×` | `2.0 px` | `1.00×`（`320 ms`） | 否 |
| `tv` | `remoteFocus` | `1.50×` | `64 px` | `1.50×` | `1.35×` | `3.0 px` | `1.15×`（`350 ms`） | 否 |
| `extensionMenubar` | `compactPointer` | `0.92×` | `24 px` | `0.85×` | `0.90×` | `1.5 px` | `0.85×`（`220 ms`） | 否 |

### 0-Token 自动化质量门禁

全仓内置纯 Python 标准库编写的 3 道自动化门禁（`< 3 秒` 完成全量校验）：

1. **零魔法数字门禁**（`qa/check_zero_magic_numbers.py`）—— 扫描五端业务源码，拦截散落 Hex 色值、原生 RGB 硬编码字面量、旧灰雾色值与非法光标样式。
2. **五端 Token 一致性门禁**（`qa/check_tokens_parity.py`）—— 强校验 5 端生成物与 SSOT 在色板、`0.5 px` 发丝线、`24 / 28 / 32 px` 控件高度、`156 / 72 px` 主侧栏、`184 / 156–260 px` 设置侧栏及 100% 实底浮层上的零漂移。
3. **仓库卫生门禁**（`qa/check_repo_hygiene.py`）—— 强制单文件 `≤ 400` 行、`0` GPL/AGPL 声明或依赖、`0` 违禁非原生框架残留。

---

## 实测体积与验证结果

以下数据均来自本仓库的真实 Release / 验证构建实测：

| 平台 | 构建产物 / 测试套件 | 实测体积 | 验证状态 | 开源许可 |
| :--- | :--- | :---: | :--- | :--- |
| **Apple** | `LuxUIApple` Release（`LuxShowcaseMac` + `LuxCore`） | **`2.5 MB`** | 单元测试全绿 · `swiftc` 无头类型检查通过 | MIT / Apache-2.0 |
| **Windows 11** | `lux-ui-win` PE32+ Showcase 可执行文件 | **`121 KB`** | C++20 与 C ABI 单测全绿 · `clang++ -Werror` 通过 | MIT / Apache-2.0 |
| **Android** | `lux-ui-android` Release APK（R8 Full Mode、`arm64-v8a`、零 Material3） | **`0.973 MiB`（`996 KB`）** | 16/16 Gradle JVM 单测全绿 · R8 静态验包通过 | MIT / Apache-2.0 |
| **HarmonyOS NEXT** | `@lux-ui/harmony` HAR（`lux-ui-harmony`） | 源码 HAR | ArkTS Token 与契约单测全绿 · 零 `: any` 逃逸 | MIT / Apache-2.0 |
| **Linux** | `lux-ui-linux` GTK4 + C11 库与 Showcase | 原生 C11 | 核心单测全绿 · C11 `-Wall -Wextra -Werror` 通过 | MIT / Apache-2.0 |
| **Layer 0 与契约** | Codegen + Contracts + QA 门禁套件 | 纯标准库 | `codegen.py --check`、`test_codegen.py`、`validate_contracts.py` 与 `tokens_parity` 全绿 | MIT / Apache-2.0 |

---

## 各端最小接入示例

### 1. Apple — Swift（macOS / iOS / iPadOS）

将 `apple/LuxUIApple` 作为 Swift Package 依赖引入（`LuxTokens`、`LuxCore`）：

```swift
import LuxCore
import LuxTokens
import SwiftUI

@main
struct MinimalLuxMacApp: App {
    @StateObject private var themeController = LuxThemeController()
    @State private var selectedNav = "home"
    @State private var sidebarWidth: CGFloat = LuxMetrics.sidebarExpandedWidth
    @State private var collapsed = false

    var body: some Scene {
        WindowGroup {
            LuxSidebarShell(
                beast: .jvs,
                brandTitle: "Lux",
                items: [LuxSidebarNavItem(id: "home", title: "工作台", systemImage: "square.grid.2x2")],
                selectedItemID: $selectedNav,
                appearanceMode: $themeController.appearanceMode,
                sidebarWidth: $sidebarWidth,
                isCollapsed: $collapsed,
                isSettingsSelected: false,
                onFeedbackTap: {},
                onSettingsTap: {}
            ) {
                Text("100% 纯原生 · 零 WebView")
            }
            .luxThemeRoot(themeController)
        }
        .windowStyle(.hiddenTitleBar)
    }
}
```

### 2. Windows 11 — C++20 与稳定 C ABI（原生支持 Rust / C++ FFI）

使用 CMake 构建 `windows/lux-ui-win`，可直接引入 C++20 头文件或通过扁平 C ABI（`lux_ui_win.h`）接入：

```c
#include "lux_ui_win.h"

int main(void) {
    bool already_running = false;
    LuxSingleInstanceHandle *guard = lux_single_instance_acquire(LUX_BRAND_JVS, &already_running);
    if (already_running) return 0;

    LuxWindowConfigC cfg = {
        .brand = LUX_BRAND_JVS,
        .theme_mode = LUX_THEME_SYSTEM,
        .direction = LUX_DIR_LTR,
        .title_utf8 = "Lux Win11",
        .width = 900,
        .height = 600,
        .enable_mica = true,
        .enable_tray = true,
    };
    LuxWindowHandle *win = lux_window_create(&cfg);
    int32_t code = lux_window_run_loop(win);
    lux_window_destroy(win);
    lux_single_instance_release(guard);
    return code;
}
```

### 3. Android — Kotlin + Jetpack Compose

引入 `android/lux-ui-android` 下的 `:lux-ui` 模块：

```kotlin
import androidx.compose.runtime.*
import com.lux.ui.components.*
import com.lux.ui.shell.*
import com.lux.ui.theme.*

@Composable
fun MinimalLuxAndroidApp() {
    var mode by remember { mutableStateOf(LuxAppearanceMode.SYSTEM) }
    var activeNav by remember { mutableStateOf("home") }

    LuxTheme(appearanceMode = mode) {
        LuxShell(
            product = LuxBrandProduct.JVS,
            navItems = listOf(LuxNavItem("home", "工作台", LuxIconGlyph.HOME)),
            selectedNavId = activeNav,
            onSelectNav = { activeNav = it },
            appearanceMode = mode,
            onAppearanceChange = { mode = it },
            onOpenFeedback = {},
            onOpenSettings = {}
        ) {
            LuxButton(label = "继续", variant = LuxButtonVariant.PRIMARY, onClick = {})
        }
    }
}
```

### 4. HarmonyOS NEXT — ArkTS + ArkUI（`@lux-ui/harmony`）

引入 `harmony/lux-ui-harmony` HAR 包：

```ts
import {
  LuxButton,
  LuxCard,
  LuxThemeMode,
  resolveLuxHairlineWidth,
  resolveLuxPalette
} from '@lux-ui/harmony';

@Entry
@Component
struct MinimalLuxHarmonyPage {
  @State private themeMode: LuxThemeMode = 'dark';

  build() {
    const palette = resolveLuxPalette(this.themeMode, true, 'standard');
    Column({ space: 16 }) {
      LuxCard({ palette, hairline: resolveLuxHairlineWidth('standard') }) {
        LuxButton({ label: '继续', variant: 'primary', palette, onTap: () => {} })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(palette.bgCanvas)
  }
}
```

### 5. Linux — 原生 GTK4 与 C11 ABI

使用 CMake 或 Meson 构建 `linux/lux-ui-linux` 并链接 `lux_ui_linux`：

```c
#include "lux_ui_linux.h"

int main(void) {
    LuxTokenSet tokens = lux_tokens_resolve(LUX_THEME_DARK, true, 2);
    LuxShellState shell;
    lux_linux_shell_init(&shell, false);

    size_t css_len = lux_linux_theme_generate_css(&tokens, NULL, 0);
    /* 在 GTK4 activate 回调中：
     *   lux_linux_theme_apply_gtk(gdk_display_get_default(), &tokens);
     *   GtkWidget *root = lux_linux_shell_create_gtk(&shell, &tokens, sidebar, main_pane);
     */
    return css_len > 0 ? 0 : 1;
}
```

---

## 仓库目录结构

```text
lux-ui/
├── tokens/
│   ├── lux-tokens.json        # Layer 0 唯一语义真相源（色板、度量、动效、6 档 formFactors）
│   ├── icons-manifest.json    # 官方单色 SVG 矢量图标清单
│   └── generated/             # 确定性代码生成产物（apple / windows / android / harmony / linux）
├── tools/
│   ├── codegen.py             # 0-Token 五端代码生成器（支持 --check 漂移校验）
│   └── test_codegen.py        # 五端一致性、WCAG AAA 对比度、行数上限与无头编译器校验套件
├── contracts/
│   ├── SHELL_AND_COMPONENTS.md    # LuxAppShell 与 14 大基础组件跨端契约
│   ├── UNIVERSAL_SETTINGS_7.md    # 7 大通用设置页数据驱动契约
│   ├── EXCLUSIVE_SLOTS_7APPS.md   # 54 项专属原生业务扩展槽位生命周期契约
│   ├── schema/                    # 机读 JSON Schema
│   └── validate_contracts.py      # 契约校验脚本
├── apple/                     # LuxUIApple + LuxUISuite（Swift / AppKit / UIKit / SwiftUI）
├── windows/                   # lux-ui-win + lux-ui-win-suite（C++20 / Win32 / Direct2D / C ABI）
├── android/                   # lux-ui-android（Kotlin / Jetpack Compose）
├── harmony/                   # lux-ui-harmony（@lux-ui/harmony ArkTS / ArkUI HAR）
├── linux/                     # lux-ui-linux（GTK4 / C11 ABI / CMake & Meson）
└── qa/
    ├── check_zero_magic_numbers.py
    ├── check_tokens_parity.py
    ├── check_repo_hygiene.py
    └── run_all_gates.py       # 0-Token QA 门禁总控入口（< 3 秒）
```

---

## 快速验证

```sh
# 1. 验证五端 Token 确定性生成与零漂移
python3 tools/codegen.py --check
python3 tools/test_codegen.py

# 2. 校验组件、通用设置页与业务槽位机读契约
python3 contracts/validate_contracts.py

# 3. 运行全仓 0-Token QA 门禁（零魔法数字、五端一致性、仓库卫生）
python3 qa/run_all_gates.py --summary-only
```

---

## 开源许可

本项目采用双开源许可协议，您可任选其一遵循：

- **MIT License**（[LICENSE-MIT](LICENSE-MIT)）
- **Apache License, Version 2.0**（[LICENSE-APACHE](LICENSE-APACHE)）

全仓零 GPL / AGPL 组件。
