# 项目 TODO 与进展快照

本页用于记录目标、当前进度与下一步计划（持续更新）。

状态标记
- [x] 已完成  - [~] 进行中  - [ ] 待办

里程碑视图
- M0 · 环境与骨架
  - [x] Xcode 安装与工程创建（iOS 17+ / SwiftUI）
  - [x] 工程 Targets：主 App `LinguaKey`、键盘扩展 `Lingua`
  - [ ] Targets 规范化命名：`LinguaKeyKeyboard`（当前为 `Lingua`）
  - [ ] App 显示名设置为“译学键盘”（当前未配置主 App 显示名）
  - [ ] Bundle ID 统一为 `com.yourid.linguakey`（当前为 `ios.dingjunjie.LinguaKey`）

- M1 · 共享逻辑（SPM）
  - [x] 本地包 `Shared` 创建与接入（App/扩展均可用）
    - 代码：`Shared/Sources/Shared/Translator.swift`
  - [x] 最小 API：`LKTranslator.shared.translate`（假实现 + 延迟模拟）

- M2 · App 侧体验（输入附件栏）
  - [x] 使用 SwiftUI `.toolbar(placement: .keyboard)` 实现“边写边译”
    - 代码：`LinguaKey/TranslatorDemoView.swift`
    - 集成：`LinguaKey/ContentView.swift` 展示 Demo
  - [ ] 语言切换、复制/粘贴、动效优化

- M3 · 键盘扩展（UIInputViewController）
  - [x] 启用完全访问：`RequestsOpenAccess = true`（联网/模型所需）
    - 配置：`Lingua/Info.plist:15`
  - [x] 顶部翻译栏（输入实时刷新 + 防抖）
    - 代码：`Lingua/KeyboardViewController.swift`
  - [ ] 最小键区（字母/空格/退格）与输入事件闭环
  - [ ] 外观/Dark Mode 自适应与安全区适配

- M4 · 数据共享
  - [ ] App Groups 能力与 Entitlements（App/扩展）
  - [ ] `UserDefaults(suiteName:)` 共享偏好/目标语言等
  - [ ] （可选）Keychain Access Group 共享敏感信息

- M5 · 扩展能力拓展
  - [ ] Widget/StandBy/Live Activity：`LinguaKeyWidget`
  - [ ] Share/Action 扩展：`LinguaKeyShare`（优先 Action 处理文本）
  - [ ] App Intents/快捷指令（如“一键翻译剪贴板”）

- M6 · 翻译实现升级
  - [ ] 接入真实 API 或本地小模型
  - [ ] 错误处理/重试/超时与缓存策略
  - [ ] 可扩展语言方向（en<->zh 等）

- M7 · 上架前准备
  - [ ] 隐私政策与权限说明（键盘“完全访问”用途声明）
  - [ ] 本地化名称/描述与图标/小组件预览
  - [ ] 真机测试用例与稳定性检查

当前快照（2025-12-14）
- Targets：
  - 已有：`LinguaKey`（App）、`Lingua`（Keyboard）、测试 Targets
  - 未建：`LinguaKeyWidget`、`LinguaKeyShare`
- 能力：
  - 键盘完全访问：已开启（`Lingua/Info.plist`）
  - App Groups：未配置
- 包与共享：
  - 本地包 `Shared` 已链接 App/扩展；最小译文 API 就绪
- UI 体验：
  - App：输入附件栏“边写边译”已可用
  - 键盘：顶部翻译栏已展示，缺少最小键区用于完整闭环

下一步建议
1) 加最小键区（A-Z/空格/退格），完成扩展内“边写边译”闭环
2) 加 App Groups + `UserDefaults(suiteName:)`，共享目标语言/开关等设置
3) 统一 Target 命名与 Bundle ID，设置主 App 显示名为“译学键盘”
4) 选择真实翻译通道（API 或本地模型）并抽象接口

