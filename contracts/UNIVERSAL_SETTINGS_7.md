# 全系 7 大通用设置页数据驱动契约（`lux.contracts.universal-settings-7.v1`）

> **权威真相源**：遵循 `sovereign-dual-iceberg-ui.md`、`sovereign-brain-ui.md`、`unified-component-metrics-ssot.md` 与 `jvs-global-visual-standard.md`。  
> **机读 Schema**：[settings-7-pages.json](file:///Users/zhanping/orca/workspaces/lux-ui/w2-contracts-slots/contracts/schema/settings-7-pages.json)  
> **Token 与原生语言约束**：全系 5 端原生 UI（Apple Swift / Windows C++20 + C ABI / Android Kotlin+Compose / HarmonyOS ArkTS+ArkUI / Linux GTK4）100% 读取 `lux-tokens.json` 生成常量，严禁硬编码魔法数字；7 大通用设置页由统一 Schema 驱动渲染，业务页自然插在「通用」与「AI 与模型」之间，**严禁设立「产品专属」杂物桶或「已自定义（L2）」侧栏项**。

---

## 一、容器架构与交互红线

1. **统一设置容器（`.settings-sb` + `.settings-main`）**：
   - 左侧设置导航栏可拖拽调宽：`156–260px`（默认 `184px`，`emo` 允许 `204px`），配备标准 `LuxResizer`（`ew-resize` 6px 柔灰光带、双击复位、RTL 镜像），顶部无框 `15×15px` 返回箭头，**底部极简不重复放反馈/设置/主题条**；
   - 右侧 `.settings-main` 强制 100% 实底（Dark `#0A0A0A` / Light `#FAFAFB`），全出血直抵窗边，固定顶部页头/副标题/分段条/搜索框，**仅下方 `.settings-body` 独立滚动且切换选项保持 `scrollTop` 不回跳**；
   - 7 大通用侧栏图标锁定 `16×16px`、`stroke-width="1.45"` 统一单色线性 SVG（`general` 双滑块、`ai_models` 四角星芒、`mcp_cli` `>_`、`permissions` 细线盾牌、`op_log` 三行列表、`advanced` `<>`、`about` 圆圈 `i`）。
2. **每端独立保存与即时热生效**：
   - 独立持久化于 `~/.config/sovereign/apps/<app>/config.json`（权限 `0600`），改一端不篡改他端，去掉显眼「同步到其他软件」大钮；
   - 普通设置修改 `< 16ms` 生效，0 弹窗，控件旁轻显 `● 已生效`（`1.5s` 淡出）；AI 改低危项弹出 `5s` 撤销 `LuxToast`；高危防失联项弹 `15s` 自动回滚轻条。
3. **跨端形态一致性（严禁移动端空壳）**：
   - 桌面独立设置窗 `⌘,` / `Ctrl+,` 打开、`Esc` 关闭；平板横屏双栏完整呈现；手机端为完整可交互二级页 + `LuxSheet` 真实选择器（带黑白对勾，严禁弹 toast 空壳）+ 7 大单色细线图标。

---

## 二、7 大通用设置页数据模型与交互规范

### 1. `general`（通用）
- **结构**：单张紧凑分组 `LuxCard`（`groupedRows: true`），左标签 + 右控件单行齐平、内部 `0.5px` 发丝线：
  1. `launchAtLogin`（开机自启动，`LuxSwitch`）；
  2. `silentLaunchToTray`（静默启动到菜单栏/托盘，`LuxSwitch`，默认 `true`）；
  3. `themeMode`（外观：`LuxSegmentedControl` 3 态 **`系统`（默认）/ `浅色` / `深色`**，严禁写「跟随系统」，同步刷新应用内 Logo 与运行态 Dock/托盘）；
  4. `language`（语言：统一叫「语言」，不写「显示语言」；顶部带向上尖角的 `LuxPopMenu` 内层滚动下拉 / 移动端 `LuxSheet`，`< 16ms` 热切零重启）。
- **唯一 30 语种清单（100% 对齐 `sovereign-i18n-core`）**：首项 `system`（系统）+ 29 门主流语种（含 `ar / fa / he` 3 门 RTL 自动触发窗控与侧栏镜像），具体代码与母语自称定义于 `settings-7-pages.json`。

### 2. `ai_models`（AI 与模型）
- **极简两段式信息架构**（固定顶栏与分段，仅下区滚动）：
  1. **顶部单行「AI 助手」卡**：左 `AI 助手` + `LuxSwitch(sm)` + `已启用/未启用` + 单行副标题；右（仅启用态显示）**统一模型选择器**（`[官方单色图标] 模型名 思考深度(低/中/高/极高) ⌄ | [最紧维度环形额度圈]`），弹层采用带尖角 `LuxPopMenu`（顶部搜索+刷新、左侧「本机/云端」双段图标栏保持滚动位、右侧模型+上下文、底部 `8px` 轨道 + `18×18px` 大圆钮 4 档思考滑块）；
  2. **下方供应商管理区**：左 `LuxSegmentedControl` 切 **`本机工具 | 云端模型`**，右 **`额度不足自动切换`**（`LuxSwitch(sm)` + `?` 提示）。
- **多账号拖拽与顺延**：同供应商 `>= 2` 账号显示 `⋮⋮` 手柄（仅手柄 `grab`）与 `#1/#2` 顺位；`+ 添加账号` 草稿与保存后均插入首位；按厂商自适应认证（浏览器 OAuth 独立目录隔离 / Device Flow / API Key / Azure·Bedrock·Vertex·Cloudflare 专属字段）；行尾 `⋯` 菜单挂 Portal `opacity: 1` 严禁祖先透明毒化。
- **诚实多维度额度与三段语义色阶**（拿不到则彻底隐藏，严禁 `ms · tok/s`）：
  - 维度：订阅 CLI 显 `5 小时` / `每周`；按量 API 显 `余额` / `月预算`；响应头返回才显 `速率 (RPM/TPM)`；三列定宽网格像素对齐；
  - 三段色阶：剩余 **`> 30%`** 中性黑白；**`11%–30%`** 琥珀黄（`#FFD60A` / `#B25000`）；**`<= 10%` 或 `429` 冷却** 警示红（`#FF453A` / `#D70015`）；仅 `剩 XX%` 变色，重置时间保持低调灰。
- **折叠与云端添加弹窗**：未安装本机工具去括号数量、用 `▸/▾` + `重新检测` + 官方安装命令一键复制；云端 0 已配置时默认露出「自定义供应商 + OpenAI/Anthropic/Gemini/Qwen/DeepSeek」+ 折叠「更多厂商」，`>=1` 时未配置全折叠；添加弹窗使用带搜索+官方图标下拉，`自定义供应商` 置顶并支持 **4 种协议**（`openai_chat_completions` / `openai_responses` / `anthropic_messages` / `google_gemini_native`）。
- **可用模型 6 枚标准单色能力图标**：`text (T)`、`reasoning (Brain)`、`vision (Eye)`、`audio (Mic)`、`video (Video)`、`image_gen (Image)` + 最大上下文窗口。

### 3. `mcp_cli`（MCP 与 CLI）
- **固定顶部 3-Tab 分段**：`LuxSegmentedControl` 切换 **`MCP | CLI | 权限`**。
- **`mcp` Tab**：`本地 stdio`（默认开，不监听端口）与 `HTTP 服务`（默认关）独立开关；多客户端一键配置（Orca / Antigravity / Gemini CLI / Claude Code / Codex / Cursor / Windsurf / OpenCode / 通用 JSON）。
- **`cli` Tab**：顶部 `PATH` 链接状态；下方能力分组默认全部收起（去括号数量），展开后展示工具名 + 风险标签 + CLI 命令复制 + 人话说明，分组与子项 `LuxSwitch(sm)` 垂直中心线严格对齐。
- **`permissions` Tab（全系唯一全局 AI 权限收口）**：
  - 顶部 **4 列等宽单选卡片**（`grid-template-columns: repeat(4, 1fr)`，严禁用 `.seg`）：`deny_all`（完全禁止）/ `read_only`（只读权限）/ `ask_approval`（请求批准，**默认**）/ `full_access`（完全访问）+ 折叠 4 列 `▸ 权限说明` + `10s` 防自锁回滚；
  - 下方 **4 列精简资源访问控制表**（去掉冗余「可见」复选框）：`资源名称与说明 | 时钟历史图标（带过滤直跳 op_log）| 权限下拉（5 项：follow_global + 4 档）| 生效状态`，与主界面单对象快捷权限双向绑定同一份数据源。

### 4. `permissions`（系统权限）
- **跨 OS 原生权限引导**：仅列当前 OS 真正需要系统级授权的权限项（开机自启归 `general`，绝不混入）；冷启动 **0 系统弹窗**（仅调用只读静默探测 API）；未开启项自动置顶。
- **布局与交互**：单行精简副标题 + 卡片正右上角与下方操作钮等大（`78×28px`）对齐的 `刷新状态`；每行含人话名称、一句话用途、`LuxStatusDot` 状态与 `去开启 / 已开启` 操作位；监听应用重新激活自动复查，强制重启生效项（如 macOS 屏幕录制）仅在待生效态显轻提示 `重启生效`。
- **多端权限键映射**：macOS（Accessibility / ScreenRecording / InputMonitoring / Microphone / Camera / Notifications）、Windows（Notifications / Microphone / Camera / FirewallRule）、iOS（Microphone / Camera / Notifications / LocalNetwork / LiveActivities / VPN）、Android（Overlay / Accessibility / NotificationListener / Microphone / Camera / VPN）、HarmonyOS（Microphone / Camera / Notification / FloatingWindow / VPN）、Linux（PortalDesktop / PipeWireAudio / PortalScreenCast）。

### 5. `op_log`（操作日志 · 时间机器）
- **独立一级侧栏项**（绝不藏入「高级」），按当前软件物理隔离，隐私字段自动脱敏；
- **固定顶部工具栏**：标题 + 副标题 + 右上 `导出日志` & `…`（内含 `清空日志…` 走 R3 强确认且协议硬禁 AI 清空）+ 筛选块（`all / human / ai / high_risk / failed`）+ 紧凑搜索框；
- **光学等大图标铁律**：`人 / AI / 异常` 三枚图标严格光学等大（`14–15pt` 视觉重心框、`1.5pt` 线重，三角异常图标微缩 `1–2px`）；时间戳前置（`HH:MM:SS · 来源`，去「通过」、`tabular-nums`）；
- **时间机器**：折叠单行支持 `撤销`；展开显示人话改前/改后 diff + 右下 **`恢复到此状态`**（合并确认弹窗，按逆序还原该时间点之后的 N 项变更）。

### 6. `advanced`（高级）
- **极简低频原则**：副标题固定 `日常使用保持默认即可`；零工程黑话、零 `(可选)` 括号、严禁左右重复渲染；仅放真实低频项（如 `打开配置文件`、`导出或导入配置快照`、低频诊断开关）；底部统一收口 **`恢复默认设置`**（仅重置应用偏好、保留用户核心数据，走 R2 确认弹窗）。

### 7. `about`（关于）
- 展示品牌 `mark-mono.svg`（随主题同步）、全小写产品名、语义版本号、开源许可证（MIT / Apache-2.0）、自然人话隐私承诺（禁「零遥测」等黑话）、极简单色 GitHub 图标直跳项目主页（禁长 URL 文字按钮）与 `检查更新`。
