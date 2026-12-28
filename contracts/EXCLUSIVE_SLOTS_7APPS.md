# 全系 7 端专属原生业务扩展槽位规范（`lux.contracts.exclusive-slots-7apps.v1`）

> **机读 Schema**：[exclusive-slots-7apps.json](file:///Users/zhanping/orca/workspaces/lux-ui/w2-contracts-slots/contracts/schema/exclusive-slots-7apps.json)  
> **覆盖范围**：全部 7 款产品（`ori` 6 项 · `mgo` 7 项 · `jvs` 8 项 · `flx` 9 项 · `sen` 8 项 · `neo` 8 项 · `emo` 8 项，共 **54 项**原生业务槽位）。  
> **通用接入红线（所有槽位强制遵守）**：
> 1. **官方原生 UI 语言硬锁定**：Apple（macOS/iOS/iPadOS）用 **Swift**、Windows 用 **C++20**（官方 Win32 + Direct2D + DirectWrite + `Windows.UI.Composition`，通过稳定 C ABI 桥接纯 Rust 业务核）、Android 用 **Kotlin + Jetpack Compose**、HarmonyOS 用 **ArkTS + ArkUI**、Linux 用 **GTK4**；
> 2. **零魔法数字铁律**：全部槽位 UI 100% 读取由 `tokens/lux-tokens.json` 生成的各端常量，严禁硬编码像素、圆角、字号或私有色值；
> 3. **零 WebView 与光学对齐**：除 `sen` 的受控外部网页原生内容宿主外，全系槽位零 WebView；所有浮层 100% 实底（禁祖先 `opacity < 1` 毒化），待机 `0%` CPU/GPU，洁净室 MIT / Apache-2.0。

---

## 零、通用原生槽位挂载契约（`LuxNativeSlot`）

每个业务槽位均通过统一的生命周期接口挂载进 `LuxAppShell` 主画布、独立无边框窗或托盘浮窗：
- `slotId`: `<app>.<snake_case>`（全局唯一）；
- `hostKind`: `canvas_embed`（主画布内嵌）/ `floating_window`（独立无边框浮窗）/ `overlay_layer`（透明叠加层）/ `popover`（托盘或锚定浮层）/ `drawer_modal`（抽屉或模态）/ `system_extension`（系统级原生扩展）；
- 统一生命周期回调：`mount(themeTokens, layoutDir, viewport)` → `updateProps(state)` → `onThemeChange(resolvedTheme)` → `onLayoutDirectionChange(ltr|rtl)` → `unmount()`（卸载必须即时释放 GPU 纹理、音频流、摄像头与定时器，回到 `0%` 待机开销）。

---

## 一、`ori`（白鹿）— 6 项专属原生槽位

| # | Slot ID | 名称 | Host | 原生能力与关键契约 |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `ori.non_activating_float` | 非抢焦浮窗 | `floating_window` | `< 30ms` 唤起，macOS `NSPanel(.nonactivatingPanel)` / Win32 `WS_EX_NOACTIVATE` + `HostBackdropBrush`，绝不抢前台应用焦点与键鼠输入 |
| 2 | `ori.fullscreen_capture_annotate` | 全屏截图标注 | `overlay_layer` | 跨显示器 HiDPI 原生屏幕帧捕获（`ScreenCaptureKit` / DXGI / PipeWire）+ 矢量框选/箭头/文字/马赛克/OCR 标注，导出后即刻释放显存 |
| 3 | `ori.dual_track_audio_waveform` | 双轨音频波形 | `canvas_embed` | 麦克风 + 系统回环双通道 60fps 实时波形与 VAD 静默检测，使用纯矢量条与 `lux-tokens.json` 中性色阶，静音自动停帧省电 |
| 4 | `ori.secret_masked_row` | 密文安全行 | `canvas_embed` | 敏感剪贴板/凭证条目默认点状遮罩、按需瞬时显隐与自动复遮，叠加防截屏/防录屏标记（`sharingType=.none` / `WDA_EXCLUDEFROMCAPTURE` / `FLAG_SECURE`） |
| 5 | `ori.virtual_clipboard_dual_translate` | 虚拟剪贴板与双栏翻译 | `canvas_embed` | 万级剪贴板历史虚拟化零掉帧列表 + 原文/译文同步滚动双栏对照区，保持 `scrollTop` 不回跳 |
| 6 | `ori.hotkey_recorder_and_49px_guide_bar` | 快捷键录制与 49px 引导条 | `floating_window` | 原生按键捕获 + 系统/应用热键冲突即时人话提示 + 固定 **`49px`** 高简洁底部/浮动快捷引导条（`tabular-nums` 键帽） |

---

## 二、`mgo`（灵狐 / 灵狐镜像）— 7 项专属原生槽位

| # | Slot ID | 名称 | Host | 原生能力与关键契约 |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `mgo.zero_latency_hw_video_slot` | 硬件零延迟视频槽 | `canvas_embed` | VideoToolbox / MediaCodec / D3D11VA / VA-API 硬件解码零拷贝直出纹理槽，支持自适应帧率与指针/触摸坐标逆映射 |
| 2 | `mgo.borderless_floating_mirror_window` | 无边框悬浮镜像窗 | `floating_window` | 独立双生图标 `mgo-mirror`（`380ms` 四角取景框动效）、无标题栏锁纵横比自由缩放、边缘吸附与置顶切换 |
| 3 | `mgo.mirror_control_center` | 镜像控制中心 | `overlay_layer` | 贴靠镜像窗的紧凑实底浮控栏：锁屏/旋转/音量/截图/录屏/剪贴板双向同步/码率画质切档，全按钮同排 `28px` 齐平 |
| 4 | `mgo.three_pane_device_file_browser` | 三栏设备文件浏览 | `canvas_embed` | 左设备与目录树 + 中文件虚拟列表 + 右预览/传输队列，栏间配标准 `LuxResizer`（`ew-resize` 6px 柔灰光带），支持跨端拖拽传输 |
| 5 | `mgo.spatial_topology_2d` | 2D 空间拓扑 | `canvas_embed` | 120Hz `0px` 死区原生画布，编排多设备物理相对位置、自动吸附边沿并绑定跨屏键鼠无缝穿越热区 |
| 6 | `mgo.mobile_remote_kb_mouse_bar` | 移动远控键鼠条 | `overlay_layer` | 手机/平板远控桌面时的原生软键盘上方拓展条（`⌘/⌃/⌥/Esc/Tab/方向键` + 单指/双指触控板切换），严格遵守 `--kb-bottom` 0px 贴边 |
| 7 | `mgo.qr_scanner_and_generator` | 扫码二维码 | `drawer_modal` | 原生扫码（AVFoundation / CameraX / `@kit.ScanKit`）配对 + 纯数学矢量 SVG 二维码生成（支持深浅反色安静区） |

---

## 三、`jvs`（白泽）— 8 项专属原生槽位

| # | Slot ID | 名称 | Host | 原生能力与关键契约 |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `jvs.unified_ai_composer` | 统一 AI 输入框 | `canvas_embed` | 多模态附件、语音/文字无缝切、`/` 快捷意图与单屏唯一主发送钮；严禁写入「↩ 发送，⇧↩ 换行」废话，严禁暴露五套件内部拆解 |
| 2 | `jvs.streaming_conversation_canvas` | 流式对话区 | `canvas_embed` | 60fps 增量 Markdown/代码/富结果卡流式渲染，用户向上回看时自动锁定滚动位绝不强行抢滚 |
| 3 | `jvs.non_activating_assistant_body_b` | 无焦点悬浮助手 Body B | `floating_window` | 复用 `LuxFloatingOrb` 6 态（`48px` 球 + `24px` 白泽标）+ 非抢焦快捷对话浮层，支持屏幕边角吸附与 `0%` 待机 CPU |
| 4 | `jvs.six_platform_device_control_live_slot` | 全 6 端控机实况槽 | `canvas_embed` | 跨 macOS/Win/Linux/iOS/Android/Harmony 实时控机画面与人话步进播报 + `0ms` 人类一键接管 + 同步驱动 iOS `LuxDynamicIsland` 5 态 |
| 5 | `jvs.parallel_matters_board` | 并行事项看板 | `canvas_embed` | 多并行任务状态聚合卡（`2px` 细进度条、自然人话阶段、高危待拍板 `#FFD60A` 置顶提醒与一键批量处置） |
| 6 | `jvs.multi_account_model_picker` | 多账号与模型选择器 | `popover` | 与 `ai_models` 100% 同源组件：单色官方图标 + 思考深度 4 档滑块 + 最紧维度三段色阶环形额度圈 + 保持滚动位 |
| 7 | `jvs.baize_brand_motion` | 白泽动效 | `canvas_embed` | 复用 `LuxBrandMotion(jvs)` B5 锐眼白泽 2 图层 `380ms` 瑞首轻昂+流云鬃毛微扬，严格绑定 `resolvedTheme` 零主题闪烁 |
| 8 | `jvs.safety_state_badge` | 安全态徽章 | `overlay_layer` | R0–R3 风险分级克制微徽章、AI 活跃态按需浮现急停条（平时隐藏）、`15s` 防失联回滚轻条与合并 R2/R3 确认卡 |

---

## 四、`flx`（游鲲）— 9 项专属原生槽位

| # | Slot ID | 名称 | Host | 原生能力与关键契约 |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `flx.network_topology_canvas` | 网络拓扑画布 | `canvas_embed` | 本机 → 分流引擎 → 出口节点 / Mesh 对等设备的 120Hz 原生矢量拓扑（支持缩放/平移/点击百分比复位，不多加冗余复位钮） |
| 2 | `flx.expandable_quota_card` | 可展开配额卡 | `canvas_embed` | 订阅卡片含 `2px` 细进度条 + 等宽中性灰用量（严禁整列刷彩），点击原地平滑展开节点统计与到期明细 |
| 3 | `flx.vector_flags_43` | 43 国矢量国旗 | `canvas_embed` | 43 国/地区纯数学矢量 SVG 国旗组件（统一圆角/比例与 `0.5px` 细描边，严禁彩色 Emoji 国旗） |
| 4 | `flx.zero_jitter_throughput` | 零抖动速率 | `canvas_embed` | 全局 `tabular-nums` + 固定位宽上下行速率数字与轻矢量波形，确保高速跳变 `0px` CLS 布局抖动 |
| 5 | `flx.qr_scanner` | 扫码 | `drawer_modal` | 原生相机/相册解析订阅与节点配置二维码（AVFoundation / CameraX / `@kit.ScanKit`），零 WebView 依赖 |
| 6 | `flx.tray_popover_332px` | 332px 托盘壳 | `popover` | 固定 **`332px`** 宽 100% 实底菜单栏/托盘浮窗（主开关、策略切换、快选节点、实时速率 + 统一 `.mb-foot` 底栏） |
| 7 | `flx.segmented_action_group_28px` | 28px 拼接操作组 | `canvas_embed` | 工具栏 `.act-group` 拼接图标组，严格锁定 **`28px`** 高（与 `.seg` 高度差 `<= 0.5px`、内部分隔 `var(--bw)` 发丝线） |
| 8 | `flx.rule_tester_and_traffic_opt_row` | 规则测试与流量优化行 | `canvas_embed` | 输入域名/IP 即时展示命中规则与出口链路 + 游戏/流媒体流量优化开关行（`LuxSwitch`） |
| 9 | `flx.mobile_vpn_native_stack` | 移动 VPN 原生栈 | `system_extension` | iOS `NEPacketTunnelProvider`（纯 Rust 扩展 `< 15 MB` 零 WebView）/ Android `VpnService` / HarmonyOS `vpnExtension` 隧道状态与授权桥接 |

---

## 五、`sen`（雪鸮）— 8 项专属原生槽位

| # | Slot ID | 名称 | Host | 原生能力与关键契约 |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `sen.unified_browser_topbar_44px` | 44px 统一浏览器顶栏 | `canvas_embed` | 固定 **`44px`** 高无原生丑标题栏融合顶栏（交通灯净距 `76–78pt`、前进/后退/刷新、单色地址与安全锁、右侧 `<= 5–6` 图标） |
| 2 | `sen.zero_bleed_native_content_host` | 0px 全出血原生内容宿主 | `canvas_embed` | `0px` 外边距全出血托管独立外部网页引擎槽（macOS `WKWebView` / Win `WebView2`·CEF / 移动原生），严禁 `<iframe>` 套娃 |
| 3 | `sen.dockable_split_pane_slot` | 可停靠分屏槽 | `canvas_embed` | 支持左右/上下多视图原生分屏停靠，分界共享 `LuxResizer`（`ew-resize` 6px 柔灰光带），面板 `0px` 严丝合缝贴合 |
| 4 | `sen.workspace_tab_tree` | 工作区标签树 | `canvas_embed` | 侧栏垂直多级树状标签 + 工作区切换胶囊（严格置于主导航底部分割线上方，绝不打乱 `.sb-foot` 三件套顺序） |
| 5 | `sen.three_layer_ai_action_halo` | 三层 AI 操作光晕 | `overlay_layer` | ① 视口轻边态势光晕 + ② 目标 DOM/区域高亮框 + ③ 顶部浮动 `0ms` 接管/暂停胶囊；减弱动效时降级为静默细框 |
| 6 | `sen.borderless_transparent_annotation_window` | 无边框透明标注窗 | `overlay_layer` | 覆盖于内容宿主上层的原生透传标注层，支持圈选、荧光笔、批注定位与点击穿透切换 |
| 7 | `sen.browser_overlay_group` | 浏览器浮层组 | `popover` | 地址栏联想、下载队列浮层、站点权限/TLS 证书卡、页内查找条，全部 100% 实底（Dark `#222224` / Light `#FFFFFF`） |
| 8 | `sen.multi_format_workbench` | 多格式工作台 | `canvas_embed` | 原生文档/源码/PDF/Markdown/图片/音视频多格式同窗阅读、结构化摘录与安全审阅工作台 |

---

## 六、`neo`（汉八刀玉蝉）— 8 项专属原生槽位

| # | Slot ID | 名称 | Host | 原生能力与关键契约 |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `neo.sparkline_growth_chart` | Sparkline 增速图 | `canvas_embed` | 纯原生矢量折线/面积微图（零重型图表库）+ `tabular-nums` Star/下载增量标，遵循低噪单色/柔化语义色阶 |
| 2 | `neo.responsive_storefront_grid` | 响应式 Storefront 网格 | `canvas_embed` | 按视口宽度断点自适应多列开源项目与跨设备应用商店卡片网格（`LuxCard` 规范，零 CLS 骨架屏占位） |
| 3 | `neo.immersive_single_card_feed` | 沉浸单卡流 | `canvas_embed` | 开源小红书发现态单卡深度浏览流，支持键盘 `↑↓`、120Hz 触控跟手翻页与即时收藏/安装触发 |
| 4 | `neo.resizable_master_detail_and_quote_block` | 可拖拽 Master-Detail 与引用块 | `canvas_embed` | 主列表与详情双栏（共享 `LuxResizer` 6px 柔灰光带与双击复位）+ 左侧细竖线结构化摘录/代码引用块 |
| 5 | `neo.leaderboard_and_pk_modal` | 排行榜与 PK 弹窗 | `drawer_modal` | 多维度开源趋势榜单 + 双项目并排核心指标/生态/协议对比 PK 模态框（100% 实底 `LuxModal`） |
| 6 | `neo.detail_drawer` | 详情抽屉 | `drawer_modal` | 桌面右侧 `320–420px` 滑出 / 移动自动降级 `LuxSheet` 底部抽屉，含版本发布、安全体检与跨设备一键安装 |
| 7 | `neo.readonly_markdown_and_source_tree` | 只读 Markdown 与源码树 | `canvas_embed` | 纯原生渲染 README/Release Notes + 虚拟化只读文件树与轻量语法高亮（零 WebView、等宽字体） |
| 8 | `neo.vendor_svg_badge_and_jade_cicada_motion` | 厂商 SVG 标与玉蝉动效 | `canvas_embed` | 第三方厂商单色官方 SVG 标（`@lobehub/icons-static-svg` 禁手画）+ `neo` 汉八刀玉蝉 `380ms` 振翼蝉蜕轴对称动效 |

---

## 七、`emo`（锦鲤）— 8 项专属原生槽位

| # | Slot ID | 名称 | Host | 原生能力与关键契约 |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `emo.adaptive_message_workbench` | 三栏/双栏自适应消息工作台 | `canvas_embed` | 桌面三栏（会话列表 / 消息流 / 详情或档案）随宽自动折叠双栏/单栏，栏间配标准 `LuxResizer`（`ew-resize` 调宽）+ 顶部「今日待清零」可折叠收件箱待办条 |
| 2 | `emo.cross_channel_bubble_and_mail_card` | 跨渠道消息气泡与邮件富卡 | `canvas_embed` | 严格 **`<= 2` 层边框**去套娃；支持引用回复、语音实时转写、默认远程图拦截（防追踪像素）、PDF 附件预览卡、Hover 悬浮快捷栏与紧凑表情回应胶囊 |
| 3 | `emo.multi_channel_composer` | 多渠道发送组合输入栏 | `canvas_embed` | 单色渠道选择胶囊、邮件模式动态展开主题/抄送/密送行、单屏唯一实心反色主发送钮（策略 B）、发出后 **`5s` 撤回**轻条与移动端软键盘 **`0px` 贴边**（`--kb-bottom` 零双重留白） |
| 4 | `emo.contact_360_and_relation_graph` | 人脉 360° 档案与轻量 2D 关系图谱 Canvas Slot | `canvas_embed` | 联系人多渠道身份聚合、历史互动时间线与承诺清单 + 120Hz 原生轻量 2D 关系图谱矢量画布（`0px` 死区缩放拖拽） |
| 5 | `emo.outbound_approval_and_throttled_broadcast` | 待确认外发审批卡与节流群发列表 | `canvas_embed` | AI 代拟外发消息的 R2/R3 待审批对比卡（人机物理分离，禁未批直发）+ 合规速率限制节流群发进度队列（可随时暂停/取消） |
| 6 | `emo.tray_quick_triage_popover` | 高频菜单栏/托盘快处小窗 | `popover` | 100% 实底菜单栏/托盘快处浮窗，聚焦未读重要消息、一键标记已清零/快速审批与统一 `.mb-foot` 底栏 |
| 7 | `emo.protocol_driven_channel_onboarding_modal` | 协议驱动通用渠道接入弹窗 | `drawer_modal` | 统一声明式 Schema 驱动多渠道绑定：内嵌原生 QR 扫码槽（WhatsApp/微信/飞书等）、浏览器 OAuth 回调与 IMAP/SMTP 邮箱自动发现 |
| 8 | `emo.moments_feed_light_card` | 朋友圈/动态流轻量卡片 | `canvas_embed` | 轻量化联系人动态/朋友圈信息流卡片（单列高信噪比、按需折叠评论与多图九宫格，零广告噪音） |
