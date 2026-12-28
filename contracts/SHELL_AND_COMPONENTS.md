# LuxUI 主壳与 14 大核心基础组件跨端契约（`lux.contracts.shell-components.v1`）

> **权威真相源**：色彩与光学基准遵循 `jvs-global-visual-standard.md`，几何尺寸与发丝线基准遵循 `unified-component-metrics-ssot.md`，动效与悬浮球/灵动岛遵循 `jvs-motion-orb-dynamic-island.md`。  
> **机读契约**：[component-api.json](file:///Users/zhanping/orca/workspaces/lux-ui/w2-contracts-slots/contracts/schema/component-api.json)  
> **覆盖 5 端官方原生 UI 语言（硬锁定）**：macOS/iOS/iPadOS **Swift**（AppKit+SwiftUI / UIKit+SwiftUI）、Windows **C++20**（官方 Win32 + Direct2D WARP + DirectWrite + `Windows.UI.Composition`，暴露稳定 C ABI 给纯 Rust 业务核）、Android **Kotlin + Jetpack Compose**（去 Material 化）、HarmonyOS **ArkTS + ArkUI**、Linux **GTK4**。  
> **零魔法数字与零 GPL 红线**：全系洁净室 MIT / Apache-2.0 自研，零 WebView，单端体积 `< 10 MB`，待机 `0%` CPU/GPU；**所有组件 100% 读取 `lux-tokens.json` 生成常量，严禁组件内硬编码魔法数字或私写色值**。

---

## 一、主壳 `LuxAppShell` 跨 5 端状态机与几何契约

`LuxAppShell` 统一托管全部 7 款产品（`ori · emo · flx · mgo · sen · jvs · neo`）的顶层窗口、双侧栏、实底主画布、托盘浮窗、RTL 镜像与严格单实例协议。

### 1.1 状态机模型（`LuxAppShellState`）
| 字段 | 类型 | 默认值 / 约束 | 跨端硬约束 |
| :--- | :--- | :--- | :--- |
| `appId` | `enum` | `ori\|emo\|flx\|mgo\|sen\|jvs\|neo` | 全小写不变，严禁首字母大写或翻译 |
| `themeMode` | `enum` | `system`（`system\|light\|dark`） | 解析为唯一 `resolvedTheme`（`light\|dark`），应用内/运行态 Dock/托盘同步切换零闪色 |
| `layoutDirection` | `enum` | `ltr`（`ltr\|rtl`） | 仅 `ar / fa / he` 为 `rtl`，实时触发窗控与毛玻璃侧栏镜像 |
| `sidebarWidth` | `number` | `156`（范围 `118..240`） | 拖拽 `< 96px` 自动吸附收起；双击 `LuxResizer` 复位 `156px` |
| `sidebarCollapsed` | `boolean` | `false` | 收起态全系锁死 `72px`（禁 `64px`/`58px`） |
| `settingsSidebarWidth` | `number` | `184`（范围 `156..260`，`emo` 默认 `204`） | 必配同款 `LuxResizer`（双击复位、RTL 反转、实时同步毛玻璃宽度） |
| `activeRoute` | `string` | 首页路由 | 切页与进出设置 `0ms` 瞬切，保留内容区 `scrollTop` |
| `windowVisible` | `boolean` | `true` | 关窗进托盘释放非必要图形缓冲，保持 `0%` 待机 CPU/GPU |
| `trayPopoverOpen` | `boolean` | `false` | 菜单栏/托盘轻浮窗，100% 实底，绝不被小窗裁切模态 |

### 1.2 光学与布局红线
1. **100% 实底主画布（零泛黄、零外框）**：
   - `.main` / `.settings-main` 显式填充实底：深色 **`#0A0A0A`**，浅色 **`#FAFAFB`**（移动端分组页 **`#F7F7F9`**）；
   - macOS（`NSVisualEffectView(.sidebar)`）与 Win11（`DWMWA_SYSTEMBACKDROP_TYPE = 2 (Mica)` + `PerMonitorV2`）仅允许左侧栏透出原生材质，右侧主画布全出血直抵上/右/下三边（`margin: 0; border-radius: 0; border: none; box-shadow: none;`），仅在侧栏交界处绘 `var(--bw)`（2× Retina `0.5px`）竖向发丝线。
2. **锁死 `.sb-foot` 双布局结构（收起永不消失铁律）**：
   - 展开态唯一自上而下顺序：**`反馈`（`square.and.pencil`）→ `设置` → `[🖥 | ☀ | ☾]`（`28px` 3 等分 `LuxSegmentedControl`）**；
   - **纯声明式双节点常驻**（禁止 `if (collapsed)` 条件销毁重建）：收起态隐藏三态条，居中显示单颗无框 `36×36px` 循环切换钮（图标 `17–18px`，水平偏差 `offsetX === 0px`）；
   - 设置页侧栏（`.settings-sb`）底部保持极简，严禁重复放置反馈/设置/主题条。
3. **整条侧栏与顶栏原生拖窗 + RTL 镜像**：
   - 捕获阶段拦截主侧栏、设置侧栏、品牌行及顶栏空白区（排除交互控件与 `LuxResizer`），映射：macOS `window.performDrag(with:)`、Windows `ReleaseCapture() + SendMessageW(WM_NCLBUTTONDOWN, HTCAPTION)`、Linux `xdg_toplevel.move`；双击顶栏触发缩放/最大化；
   - RTL 下自动镜像：macOS 交通灯移至右上（`close` 最右）且 `NSVisualEffectView(.sidebar)` 移至右侧；Windows/Linux `[— □ ×]` 移至左上 `[× □ —]`；`LuxResizer` 拖拽增量自动取反。
4. **托盘浮窗（`LuxTrayPopover`）与图标**：
   - 图标统一整幅渲染 `tray-mono.svg`（完整 `0 0 512 512` viewBox，严禁裁边）；
   - 底栏 `.mb-foot` 唯一结构：**左：打开主窗口 + `square.and.pencil` 反馈图标 · 右：紧凑 `[🖥 | ☀ | ☾]`（宽 `88–92px`、高 `28px`）**。
5. **严格单实例协议（Single-Instance Protocol）**：
   - **macOS**：`Info.plist` `LSMultipleInstancesProhibited = true` + 启动时按 `bundleIdentifier` 检查 `NSRunningApplication`，若已运行则通过本地 UDS（`$TMPDIR/lux-<app>.sock`）发送 `activate(payload)` 并以退出码 `0` 结束；主进程在 `applicationShouldHandleReopen:` 唤起主窗并播一次 `LuxBrandMotion`；
   - **Windows**：启动首行创建命名互斥锁 `CreateMutexW(NULL, TRUE, L"Local\\LuxUI.<app>.SingleInstance")`，若返回 `ERROR_ALREADY_EXISTS`，通过命名管道 `\\.\pipe\lux-<app>-ipc` 发送唤醒与深链参数并调用 `AllowSetForegroundWindow` 切回已存在主窗后退出；
   - **Linux**：`flock(LOCK_EX | LOCK_NB)` 锁定 `$XDG_RUNTIME_DIR/lux-<app>.lock`，冲突时经 `$XDG_RUNTIME_DIR/lux-<app>.sock` 发送 `activate` 并退出；
   - **iOS / Android / HarmonyOS**：平台单实例启动模式（iOS Scene 复用 / Android `launchMode="singleTask"` / HarmonyOS `launchType: "singleton"`）。

---

## 二、14 大核心基础组件接口契约

所有基础组件在 5 端共享统一语义名称、Props、事件与精确光学几何参数（2× Retina `--bw = 0.5px`，1× `--bw = 1px`，非高对比度下严禁任何控件描边 `>= 1.5px`）。

| # | 组件名 | 关键尺寸与光学红线 | 核心 Props / State / Events |
| :-: | :--- | :--- | :--- |
| 1 | **`LuxCard`** | 深 `#161616` + `inset 0 0.5px 0 rgba(255,255,255,0.06)`；浅 `#FFFFFF` + `0 1px 2px rgba(15,23,42,0.045)`；边 `var(--bw) solid var(--border)`；圆角 `10px`（内行首尾 `9.5px`）；禁卡片套卡片 | `surface: primary\|secondary`, `padding`, `groupedRows`, `interactive`, `header`, `footer` |
| 2 | **`LuxSegmentedControl`** | 严格高 **`28px`**（误差 `<=0.5px`），`padding: 2px`，`gap: 2px`，圆角 `7px`；外槽 `var(--bw)`（`0.5px`）极细边（深 `rgba(255,255,255,0.08)` / 浅 `rgba(15,23,42,0.07)`），槽底深 `#0E0E0E` / 浅 `#ECEEF2`；**内滑块 `border: none`（`0px` 边）**、圆角 `5px`、激活底深 `#2A2A2A` / 浅 `#FFFFFF` | `options[]`, `selectedKey`, `fullWidth`, `variant: content\|themeBar`, `onChange(key)` |
| 3 | **`LuxButton`** | 三档定高：**`xs: 24px`**（r `6px`, `11.5px`, `0 8px`）/ **`sm: 28px`**（r `7px`, `12px`, `0 10px`，纯图标 `28×28px`，与工具栏 `.seg` 高度差 `<=0.5px`）/ **`md: 32px`**（r `7px`, `12.5px`, `0 12px`）；策略 B 主 CTA 单屏严格 `<= 1`（深 `#F5F5F5/#0A0A0A`，浅 `#111318/#FFFFFF`） | `variant: primary\|secondary\|ghost\|destructive`, `size: xs\|sm\|md`, `icon`, `loading`（透明占位防宽抖）, `disabled`, `cooldownSec`, `onClick` |
| 4 | **`LuxSwitch`** | 标准 **`36×20px`**（圆钮 `16px`）/ 紧凑 **`28×16px`**（圆钮 `12px`）；**深色 OFF 轨 `rgba(255,255,255,0.22)` + 柔灰圆钮 `#9A9A9A`**（禁纯白亮钮或纯黑隐身）；深色 ON `#F5F5F5`/`#0A0A0A`；浅色 OFF `rgba(15,23,42,0.18)`/`#FFFFFF`；浅色 ON `#111318`/`#FFFFFF`；RTL 自动镜像 | `checked`, `size: md\|sm`, `disabled`, `label`, `onChange(checked)` |
| 5 | **`LuxPopMenu`** | **100% 不透明实底**（深 `#222224` / 浅 `#FFFFFF`，`alpha=1.0`, `backdropFilter=none`）；顶部居中尖角随触发器中线动态算 `--arrow-x`；外容器 `overflow: visible`、滚动区内置防裁尖角；**强制 Portal 挂顶层 `opacity: 1`，严禁被祖先 `opacity < 1` 毒化** | `open`, `anchorRect`, `items[]`, `searchable`, `maxHeight`, `onSelect(id)`, `onDismiss` |
| 6 | **`LuxModal`** | 100% 实底（深 `#222224` / 浅 `#FFFFFF`），圆角 `16px`，宽 `440–480px`（`⌘K` 宽 `580–620px` 居上 `18–22%`）；轻遮罩（浅 `rgba(0,0,0,0.12)` / 深 `rgba(0,0,0,0.38)`）；入场 `200ms --ease-out`（`opacity` + `scale(0.98→1)`）；R3 强制冷却/确认词/Touch ID 且禁「不再提示」 | `open`, `title`, `size: sm\|md\|cmdk`, `riskTier: r0\|r1\|r2\|r3`, `dismissible`, `confirmCooldownSec`, `onClose` |
| 7 | **`LuxSheet`** | 桌面侧滑抽屉（`320–420px`）自动在移动端降级为 **Bottom Sheet**（顶居中 `36×4px` 拖把、跟手下滑关闭、防软键盘 `--kb-bottom` 双重留白、键盘开启首点遮罩仅 `blur` 不关）；100% 实底；动画 `260ms --ease-out` | `open`, `placement: right\|bottom`, `detents: medium\|large\|fit`, `keyboardAware`, `onDismiss` |
| 8 | **`LuxTextInput`** | 单行高 `28px`/`32px`（移动端字号 `>= 16px` 防 iOS 缩放）；底深 `#1F1F1F` / 浅 `#FFFFFF`，边 `var(--bw) solid var(--border)`（聚焦提至 `--border-strong`，禁空闲亮白框）；零废话占位符（严禁写「↩ 发送，⇧↩ 换行」）；禁 `textarea` 拉伸柄 | `value`, `placeholder`, `size: sm\|md`, `multiline`, `secret`, `clearable`, `leadingIcon`, `trailingSlot`, `onChange`, `onSubmit` |
| 9 | **`LuxStatusDot`** | 珠宝感极克制圆点 **`6px` / `7px`**（高危悬浮球角标 `8px` 带 `1.5px #0A0A0A` 隔离边）；深色 绿 `#30D158` / 蓝 `#64D2FF` / 黄 `#FFD60A` / 红 `#FF453A` / 灰 `#888888`；浅色 `#248A3D` / `#0071E3` / `#B25000` / `#D70015` / `#68707C` | `tone: success\|info\|warning\|danger\|neutral`, `size: 6\|7\|8`, `pulse`（仅审批/活跃控机态允许）, `ariaLabel` |
| 10 | **`LuxResizer`** | 宽 **`6px`** 居中骑跨 `var(--bw)` 发丝线（`margin: 0 -3px`, `z-index: 35`）；唯一指针 **`ew-resize`**（`0` 处 `col-resize`）；静止 `transparent` → Hover `rgba(128,128,128,0.18)` → Drag `rgba(128,128,128,0.28)`；拖拽中锁全局指针并禁宽度过渡；支持双击复位与 RTL 取反 | `orientation: vertical`, `value`, `min`, `max`, `defaultValue`, `collapseThreshold`, `rtl`, `onResize`, `onReset` |
| 11 | **`LuxToast`** | 100% 实底紧贴内容宽度（`fit-content; max-width: 420px`，严禁撑满父宽）；**全端严禁带 App Logo**；最多同屏 `3` 条、单条 `<= 2` 行；常规 `3000–4000ms` 自动淡出（Hover 暂停）；支持 `5s` AI 一键反悔（`撤销` + `2px` 中性倒计时细线）与 `15s` 防失联回滚条 | `id`, `message`, `variant: info\|undo\|rollback\|error`, `durationMs`, `actionLabel`, `onAction`, `onDismiss` |
| 12 | **`LuxIcon`** | 侧栏导航与底栏图标统一 `18–19px`（设置侧栏 `16px`，`stroke-width: 1.45–1.75` 圆角端点）；收起态主题钮 `17–18px` 绝对居中；「反馈」锁死 `square.and.pencil`；第三方 AI 品牌严禁手画，必须引用 `@lobehub/icons-static-svg` 单色库 `24×24px` 居中；品牌标 `mark-mono`/`tray-mono` 完整 `512×512` viewBox 禁裁边 | `name`, `source: system\|lux\|thirdParty\|brand`, `size`, `strokeWidth`, `opticalOffset`, `mirrorInRtl` |
| 13 | **`LuxBrandMotion`** | 官方 8 枚灵兽（7 产品 + `mgo-mirror`）点击微动效：**总时长 `360–420ms`**（主体 `380–420ms`，节流 `1.2s`，仅播 1 轮，播完释放定时器 `0%` CPU）；首末帧 100% 等于官方静态 SVG（禁重画）；严格绑定同一 `resolvedTheme` 防 Dock/任务栏深浅闪烁；尊重系统减弱动效 | `brandId`, `resolvedTheme`, `trigger: click\|reopen\|coldStart`, `reducedMotion`, `onComplete` |
| 14 | **`LuxFloatingOrb` + `LuxDynamicIsland`** | **桌面悬浮球（6 态）**：默认 `48px` 圆球（深 `#141416`+`0.5px rgba(255,255,255,0.14)` / 浅 `#FFFFFF`+`0.5px rgba(15,23,42,0.10)`）+ 居中 `24px` 灵兽标，覆盖 `idle`（0% CPU）/`wake`（`420ms` 涟漪+`380ms` 灵兽打招呼）/`listening`（`#64D2FF` 光环+3 柱声纹）/`working`（`220°` 冷银流光）/`replying`（`#30D158` 单闪+颔首）/`needs_approval`（`8px #FFD60A` 慢呼吸点）。<br>**iOS 灵动岛（5 态）**：纯 OLED `#000000` 底，Compact `18pt` / Expanded `44pt` 圆角，覆盖 `compact_controlling` / `compact_approval` / `minimal` / `expanded_controlling`（`~364×156pt`，底双胶囊 `暂停` + `立即接管` 0ms 交权）/ `expanded_approval`（`~364×164pt`，底双胶囊 `拒绝` + `确认执行`）+ 锁屏/StandBy 同步卡 | `orbState: idle\|wake\|listening\|working\|replying\|needs_approval`, `islandState: compact_controlling\|compact_approval\|minimal\|expanded_controlling\|expanded_approval`, `stepText`, `progress`, `onTakeover`, `onApprove`, `onReject` |

---

## 三、跨 5 端原生平台映射与无障碍铁律

| 能力维度 | Apple (`LuxUIApple`) | Windows (`lux-ui-win`) | Android (`lux-ui-android`) | HarmonyOS (`lux-ui-harmony`) | Linux (`lux-ui-linux`) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **官方原生 UI 语言** | **Swift**（AppKit+SwiftUI / UIKit+SwiftUI） | **C++20**（Win32+Direct2D+DirectWrite+Composition，暴露 C ABI 给纯 Rust 业务核） | **Kotlin + Jetpack Compose** | **ArkTS + ArkUI** | **GTK4** |
| **Token 零魔法数字** | 100% 读 `lux-tokens.json` 生成 Swift 常量 | 100% 读 `lux-tokens.json` 生成 C++20 `constexpr` 常量 | 100% 读 `lux-tokens.json` 生成 Kotlin `object` 常量 | 100% 读 `lux-tokens.json` 生成 ArkTS `const` 常量 | 100% 读 `lux-tokens.json` 生成 GTK4/C 常量 |
| **渲染与材质** | AppKit `NSVisualEffectView(.sidebar)` + SwiftUI / UIKit | C++20 Win32 + WARP Direct2D (`d3d10warp.dll`) + DirectWrite + Win11 Mica + `HostBackdropBrush` | Kotlin Jetpack Compose（去 Material You 紫蓝偏色，纯中性黑白） | ArkTS ArkUI（纯中性色阶 + `@kit.ScanKit`/HUKS） | GTK4 / Wayland `xdg-toplevel` |
| **高 DPI 与发丝线** | `1.0 / backingScaleFactor`（`0.5pt` @2x） | PE 必嵌 `PerMonitorV2` + Direct2D `0.5dip` 物理像素对齐 | `0.5.dp` (`1px` physical) | `0.5vp` / `1px` | Cairo/GSK scale-aware `0.5px` |
| **光标与拖拽** | 单一根视图 `cursorUpdate` + `window.trackEvents`（`0px` 死区） | `IDC_SIZEWE` (`ew-resize`) + `WM_NCLBUTTONDOWN(HTCAPTION)` | 触摸手势 + 折叠屏 `WindowMetrics` 3 档 | 触摸手势 + `avoidAreaChange` | `ew-resize` + `xdg_toplevel.move` |
| **软键盘与安全区** | `UIKeyboardWillChangeFrameNotification` | IME 候选窗口避让 | `SOFT_INPUT_ADJUST_NOTHING` + `WindowInsetsCompat.Type.ime()` | `avoidAreaChange(TYPE_KEYBOARD)` | Wayland `text-input-v3` |
| **减弱动效** | `accessibilityDisplayShouldReduceMotion` / `isReduceMotionEnabled` | `SPI_GETCLIENTAREAANIMATION` | `ANIMATOR_DURATION_SCALE` | 系统减弱动效开关 | GNOME `enable-animations` |
| **无障碍角色** | `AXButton` / `AXCheckBox` / `AXRadioGroup` | UI Automation (`ControlType`) | Compose `Semantics` (`Role`) | `accessibilityRole` | ATK / AccessKit (`Role`) |
