# 键盘扩展（全系统可用）与 KeyboardKit 可定制能力概览

目标：在“译学键盘”中复用 KeyboardKit 提供的系统风格键盘，并在键盘上方与按键层做与翻译相关的自定义。

本文基于 KeyboardKit 官方文档（docs.keyboardkit.com）梳理：能做什么、怎么做、与本项目的推荐落地方案。

使用前提（不考虑付费版）
- 只使用 KeyboardKit 开源版，不使用 KeyboardKit Pro 的任何能力。
- 文中出现的 Pro 功能均给出“开源替代/取舍”方案，不纳入当前范围。

## 快速集成（摘要）
- 依赖管理：用 SPM 引入 `KeyboardKit`（主 App 与键盘扩展 Target 均可引用，按官方指南用 `KeyboardInputViewController` 接管扩展控制器）。
- 定义 `KeyboardApp`：在主 App 里集中配置 `appGroupId`、`locales`、`deepLinks` 等；扩展端用 `setup(for: .myApp)` 复用该配置。（不开启或使用任何 `licenseKey` 相关逻辑）
- SwiftUI 键盘视图：在 `viewWillSetupKeyboardView()` 中调用 `setupKeyboardView { controller in ... }`，返回自定义的根视图（通常是 `KeyboardView`，再定制 toolbar/布局/样式）。
- Full Access：翻译需要联网，务必在扩展 `Info.plist` 中启用 `RequestsOpenAccess = true`，并在 App 内引导用户开启。

最小代码（示意）
```swift
import KeyboardKit

extension KeyboardApp {
    static var lingua: KeyboardApp {
        .init(
            name: "LinguaKey",
            appGroupId: "group.your.app",
            locales: .keyboardKitSupported
        )
    }
}

final class KeyboardController: KeyboardInputViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        setup(for: .lingua) { _ in }
    }
    override func viewWillSetupKeyboardView() {
        setupKeyboardView { [unowned self] c in
            RootKeyboardView(state: c.state, services: c.services)
        }
    }
}

struct RootKeyboardView: View {
    let state: Keyboard.State
    let services: Keyboard.Services
    @EnvironmentObject private var ctx: KeyboardContext

    var body: some View {
        VStack(spacing: 8) {
            TranslateBar() // 顶部翻译栏（自定义）
            KeyboardView(state: state, services: services) // 系统风格键盘
        }.padding(8)
    }
}
```

## 能力地图（可做的自定义）

围绕翻译键盘的典型需求，按重要性分组：

### 核心输入与布局
- 系统风格键盘视图：`KeyboardView`（Essentials - KeyboardView）渲染字母、数字、符号与自定义类型；自动接入手势、样式与调用栈。
- 布局引擎：`KeyboardLayout` + `KeyboardLayout.InputSet`
  - 用 `KeyboardLayout.standard(for:)` 获取标准布局后再增删改行列（例如增加“译文复制”“语种切换”“设置”按钮）。
  - 自定义键盘类型：`Keyboard.KeyboardType.custom(named:)`，结合 `keyboardContext.keyboardType` 切换“GIF/表情/翻译设置”等页面。
- 动作体系：`KeyboardAction` + `KeyboardActionHandler`
  - 继承 `KeyboardAction.StandardActionHandler` 覆写 `handle(_ gesture:on:)` 或 `handle(_:)`，实现：
    - 空格键触发即时翻译/自动插入译文
    - 长按删除连续退格、双击空格插入句号等
  - 通过 `controller.services.actionHandler = CustomActionHandler(controller: self)` 注入。

### 翻译栏与候选交互
- 工具栏：给 `KeyboardView` 传入 `toolbar` 闭包，或使用 `keyboardToolbarStyle` 修改样式；用于展示译文、复制、目标语选择、开关“随写随译”。
- 候选/自动补全（开源版实现）：不开启 Pro 的 `Autocomplete`。我们将用自定义候选条实现基础候选：
  - 依据已输入文本给出“译文/同义词/改写”三类轻量候选；
  - 数据来源为我们自己的翻译/改写服务或内置词表；
  - UI 仍放在工具栏或键盘首行，点击插入到编辑区。
- 气泡/长按派生：`keyboardCalloutActions(_:)` 可自定义长按二级动作（例如字母长按显示变体/快捷短语/片段翻译）。

### 体验与外观
- 样式：使用 `KeyboardStyle` 与各视图的 `Style`/修饰符自定义圆角、间距、阴影、对比度等。
- 主题：不开启 Pro 的主题引擎。我们通过样式修饰符实现浅色/深色/高对比度三套内建样式。
- 反馈：`Feedback` 音效 + 触感；为按压/删除/提交配置触感反馈（可开关）。
- 手势：`Gestures` 支持点按、长按、重复、拖拽等；可为翻译键设置“上滑复制、下滑清空”。

### 多语言与本地化
- 本地化：内置多语言工具与 layout 适配（LTR/RTL）；可在扩展 `Info.plist` 固定 `PrimaryLanguage`、`PrefersRightToLeft`。
- 语种切换：在工具栏或自定义键里切换 `from/to` 语言，并持久化到设置存储（见下）。

### 能力扩展（可选）
- AI：不依赖 Pro 的 AI 接口。统一走我们自有的 `LKTranslator`/改写 API（可在主 App 配置 API Key）。
- 语音：`Dictation` 触发系统听写（若使用）；或在工具栏提供“语音翻译”入口到主 App。
- 表情与字体：`Emojis`、`Fonts` 可添加表情页或花体输入（基础版可用）。
- 剪贴板：`Clipboard` 自定义片段与系统剪贴板联动（例如“一键复制译文”）。
- 外接键盘：`External` 检测硬件键盘；在硬件键盘场景下仅展示翻译工具栏。
- 主 App 互通：`Host` 与 `Navigation` 从键盘打开主 App 指定页面（如“设置/登录”）。

### 状态、设置与数据同步
- 键盘状态：`Status` 检测是否启用/是否 Full Access，在工具栏或主 App 显示并引导。
- 设置：不开启 Pro 的成套设置界面。我们在主 App 自建设置页，使用 SwiftUI 表单实现目标语、主题、触感开关等。
- 同步：使用 `App Group` + 自定义 `UserDefaults` 存储，在 App 与扩展之间同步语言、主题、偏好与账号态。

## 与“译学键盘”的推荐落地
- 顶部翻译栏：
  - 作为 `KeyboardView` 的 `toolbar`，展示译文、复制、换向（中→英/英→中）与语种菜单。
  - 从 `textDocumentProxy.documentContextBeforeInput` 取文本，`Task` 防抖后调用 `LKTranslator.shared.translate`；网络失败时降级为空/提示。
- 布局：从 `KeyboardLayout.standard(for:)` 出发，底行追加自定义键：`翻译`（插入译文/切换显示模式）、`设置`、`语言`。
- 动作：自定义 `KeyboardActionHandler`
  - `space`：在英文句尾自动触发翻译并插入括注（可配置）。
  - `return`：若译文非空，二次点按将译文替换源文或新起一行附译文。
  - `backspace`：按住连续删除；在中文引号、括号配对上智能跳删。
- 主题与样式：使用 `KeyboardStyle` 自定义三套样式（浅色/深色/高对比），不引入 Pro 主题。
- 数据同步：使用 `App Group` 将目标语言、是否随写随译、主题、账号等设为共享偏好；主 App 提供完整设置并可引导到系统设置开启 Full Access。
- 隐私与合规：
  - 仅在 Full Access 开启时请求翻译；
  - 清晰披露“仅用于翻译，不收集敏感输入”；
  - 为含敏感字段的输入框（如密码）跳过处理（可通过 `keyboardContext`/输入特征判断）。

## 开发注意事项
- 控制器与视图引用：使用 `setupKeyboardView { [weak/unowned self] controller in ... }`，避免循环引用。
- 性能：扩展内存与 CPU 严格，翻译调用需防抖、限频与取消；考虑对超长文本只取“光标前后片段”。
- 离线与降级：网络不可用或服务异常时，保持键盘可用、工具栏显示简洁提示。
- 版本差异：KeyboardKit API 随版本演进，注意按文档示例对应主版本（10.x 及以上常见 `KeyboardInputViewController` + `KeyboardView` 组合）。

## 下一步实施清单
- 引入 `KeyboardKit`（SPM）并创建 `KeyboardController: KeyboardInputViewController`。
- 用 `setup(for: .lingua)` 接好 `KeyboardApp`；替换现有扩展控制器。
- 实现 `RootKeyboardView`（`TranslateBar` + `KeyboardView`）。
- 自定义 `KeyboardActionHandler`（空格/回车等动作增强）。
- 从 `KeyboardLayout.standard(for:)` 派生布局并追加自定义键。
- 建立 `App Group` 偏好与主 App 设置页；显示启用/Full Access 状态与引导。

参考文档
- Getting Started, Essentials, KeyboardView, Actions, Layout, Callouts, Styling, Themes, Status, Settings, Developer Guides 等（均可在 docs.keyboardkit.com 查阅对应页面）。
