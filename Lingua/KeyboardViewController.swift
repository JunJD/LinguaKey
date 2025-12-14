//
//  KeyboardViewController.swift
//  Lingua
//
//  Created by junjie ding on 2025/12/14.
//

import KeyboardKit
import SwiftUI
import Shared
import UIKit

// App-level config used by both the main app and the keyboard extension.
extension KeyboardApp {
    static var lingua: KeyboardApp {
        .init(
            name: "LinguaKey",
            bundleId: "ios.dingjunjie.LinguaKey",
            keyboardBundleId: "ios.dingjunjie.LinguaKey.Lingua",
            appGroupId: "group.dingjunjie.LinguaKey", // 与 entitlements 保持一致
            locales: .keyboardKitSupported
        )
    }
}

// Observable translation model used by the SwiftUI root view.
final class KKTranslationModel: ObservableObject {
    @Published var translated: String = ""
    private var task: Task<Void, Never>? = nil

    // 根据偏好设置刷新译文（带防抖）
    func refresh(with text: String, to target: LKLanguage) {
        task?.cancel()
        let snapshot = text
        task = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 250_000_000) // debounce 250ms
            if Task.isCancelled { return }
            let result = try? await LKTranslator.shared.translate(snapshot, from: .auto, to: target)
            await MainActor.run { [weak self] in self?.translated = result ?? "" }
        }
    }
}

// KeyboardKit-based controller that renders a system-style keyboard
// and our custom translation bar above it.
class KeyboardViewController: KeyboardInputViewController {
    private let model = KKTranslationModel()
    private let prefs = LKPreferences.shared // 共享偏好（App Group）
    private var lastQuickTypeQuery: String = "" // 记录上次用于 QuickType 的查询片段，避免重复计算
    private var pinyinHandler: PinyinActionHandler?
    private let pinyinDebug = PinyinDebugStore()

    override func viewDidLoad() {
        super.viewDidLoad()
        // 配置 App Group，使主 App 与扩展读写同一份偏好
        // 注意：请把此处替换为你的真实 App Group ID
        LKPreferences.configure(appGroupId: "group.dingjunjie.LinguaKey")

        // 初始化 KeyboardKit（使用我们在 KeyboardApp.lingua 中定义的配置）
        setup(for: .lingua)

        // 让空格键长按弹出“语言/键盘切换”菜单，方便切换到系统中文键盘
        state.keyboardContext.spaceLongPressBehavior = .openLocaleContextMenu
        // 确保自动大小写开启（不影响手动 Shift）
        state.keyboardContext.settings.isAutocapitalizationEnabled = true

        // 安装拼音动作处理器：当目标语言为中文时启用
        let provider = StaticPinyinProvider()
        let handler = PinyinActionHandler(
            controller: self,
            isPinyinEnabled: { [weak self] in self?.prefs.pinyinEnabled ?? false },
            provider: provider,
            debug: pinyinDebug
        )
        services.actionHandler = handler
        pinyinHandler = handler
    }

    override func viewWillSetupKeyboardView() {
        // 不调用 super，直接设置自定义根视图，避免重复构建

        setupKeyboardView { [unowned self] controller in
            LinguaKeyboardRootView(
                state: controller.state,
                services: controller.services,
                model: model,
                prefs: prefs,
                directInsert: { [weak controller] text in controller?.insertText(text) },
                pinyin: pinyinDebug
            )
        }
    }

    override func textDidChange(_ textInput: UITextInput?) {
        super.textDidChange(textInput)
        // 当输入变化时，按偏好决定是否刷新翻译
        let text = textDocumentProxy.documentContextBeforeInput ?? ""
        if prefs.autoTranslateEnabled {
            model.refresh(with: text, to: prefs.targetLanguage)
        }

        // 更新 QuickType 候选（最小实现版：基于 UITextChecker 的英文拼写建议/补全）
        updateQuickTypeSuggestions(from: text)
    }

    // 避免在拼音合成期间被默认的自动补全流程清空候选
    override func textDidChangeAsync(_ textInput: UITextInput?) {
        if let p = pinyinHandler, p.isActive, p.hasComposition {
            setKeyboardCase(state.keyboardContext.preferredKeyboardCase)
            return
        }
        super.textDidChangeAsync(textInput)
    }
}

// Root SwiftUI view: translation bar + KeyboardKit keyboard.
struct LinguaKeyboardRootView: View {
    let state: Keyboard.State
    let services: Keyboard.Services
    @ObservedObject var model: KKTranslationModel
    @ObservedObject var prefs: LKPreferences
    let directInsert: (String) -> Void
    @ObservedObject var pinyin: PinyinDebugStore

    var body: some View {
        let root = VStack(spacing: 8) {
            TranslationBar(
                translated: model.translated,
                prefs: prefs,
                insertAction: { directInsert($0) },
                switchLang: switchTargetLanguage,
                nextKeyboard: { services.actionHandler.handle(.press, on: .nextKeyboard) },
                pinyin: pinyin
            )
            KeyboardView(
                state: state,
                services: services,
                buttonContent: { $0.view },
                buttonView: { $0.view },
                collapsedView: { $0.view },
                emojiKeyboard: { $0.view },
                // 使用 KeyboardKit 自带的 Autocomplete.Toolbar 作为 QuickType 栏
                // 目前不接入数据服务，展示区域与交互保持在位，后续可填充候选
                toolbar: { params in
                    ZStack(alignment: .leading) {
                        params.view
                        if state.autocompleteContext.suggestions.isEmpty {
                            Text("候选将在此显示…")
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 12)
                        }
                    }
                }
            )
        }
        .padding(8)
        // 根据偏好设置应用外观（不开 Pro，用系统浅/深色；高对比度近似为深色）
        let scheme: ColorScheme? = (prefs.theme == .light) ? .light : (prefs.theme == .dark || prefs.theme == .highContrast) ? .dark : nil
        return root
            .preferredColorScheme(scheme)
            .onAppear { pinyin.isEnabled = prefs.pinyinEnabled }
            .onChange(of: prefs.pinyinEnabled) { newValue in pinyin.isEnabled = newValue }
    }

    // 切换目标语言（中/英）
    private func switchTargetLanguage() {
        prefs.targetLanguage = (prefs.targetLanguage == .zh) ? .en : .zh
    }
}

// MARK: - QuickType（最小占位实现）
private extension KeyboardViewController {
    /// 根据光标前文本，基于 iOS 官方 `UITextChecker` 生成简单候选。
    /// - 当前仅针对拉丁字母（如英文），中文候选留空（后续可接入你的服务）。
    /// - 逻辑尽量轻量，避免阻塞输入；包含去抖、去重与数量上限。
    func updateQuickTypeSuggestions(from beforeInput: String) {
        // 若拼音合成启用且有缓冲，交由拼音处理器维护候选
        if let p = pinyinHandler, p.isActive, p.hasComposition {
            return
        }
        // 1) 提取光标前的“当前词”（连续字母或连续中文，取最后一段）
        let token = Self.extractLastToken(from: beforeInput)
        // 若与上次相同则跳过，减少重复开销
        if token == lastQuickTypeQuery { return }
        lastQuickTypeQuery = token

        // 空词时清空候选
        guard !token.isEmpty else {
            state.autocompleteContext.suggestions = []
            return
        }

        // 2) 仅对拉丁字母做拼写建议/补全；中文返回空（保留 QuickType 区域）
        if token.containsHanCharacters {
            state.autocompleteContext.suggestions = []
            return
        }

        // 3) 选择语言：优先使用当前键盘语言标识，否则回退英文
        let preferredId = state.keyboardContext.locale.identifier
        let available = Set(UITextChecker.availableLanguages)
        // 将如 "en-US" 规范化为 "en_US" 以匹配系统列表
        let normalizedPreferred = preferredId.replacingOccurrences(of: "-", with: "_")
        let lang = available.contains(normalizedPreferred) ? normalizedPreferred : (
            available.contains("en_US") ? "en_US" : (available.first ?? "en_US")
        )

        // 4) 基于 UITextChecker 获取补全与猜测
        let checker = UITextChecker()
        let ns = token as NSString
        let full = NSRange(location: 0, length: ns.length)

        var results = [String]()
        if let comps = checker.completions(forPartialWordRange: full, in: token, language: lang) {
            results.append(contentsOf: comps)
        }
        let miss = checker.rangeOfMisspelledWord(in: token, range: full, startingAt: 0, wrap: false, language: lang)
        if miss.location != NSNotFound, let guesses = checker.guesses(forWordRange: miss, in: token, language: lang) {
            results.append(contentsOf: guesses)
        }

        // 5) 规整结果：去重、去除与原词相同的项、保留最多 3 个
        let filtered = Array(
            LinkedHashSet(elements: results)
                .filter { $0.caseInsensitiveCompare(token) != .orderedSame }
                .prefix(3)
        )

        // 6) 映射到 KeyboardKit 的 Suggestion，并通过禁用型 Service 托管给系统流程
        //    这样后续 KeyboardKit 的 performAutocomplete() 不会把我们手动设置的候选清空。
        let suggestions = filtered.map { Autocomplete.Suggestion(text: $0) }
        let svc = Autocomplete.DisabledAutocompleteService(suggestions: suggestions)
        svc.locale = state.keyboardContext.locale
        services.autocompleteService = svc

        // 立即刷新一次，以减少等待异步 textDidChangeAsync 回调的延迟感
        state.autocompleteContext.suggestions = suggestions
    }

    /// 提取最后的“词片段”：
    /// - 连续中文（\p{Han}+）或连续拉丁字母/撇号（[A-Za-z']+）
    static func extractLastToken(from text: String) -> String {
        guard !text.isEmpty else { return "" }
        let pattern = "(\\p{Han}+|[A-Za-z']+)$"
        if let regex = try? NSRegularExpression(pattern: pattern, options: []) {
            let ns = text as NSString
            let range = NSRange(location: 0, length: ns.length)
            if let match = regex.firstMatch(in: text, options: [], range: range) {
                return ns.substring(with: match.range)
            }
        }
        return ""
    }
}

// 小工具：检测是否包含中文字符
private extension String {
    var containsHanCharacters: Bool {
        range(of: "\\p{Han}", options: .regularExpression) != nil
    }
}

// 有序去重集合，保持原顺序
private struct LinkedHashSet<Element: Hashable>: Sequence {
    private var array: [Element] = []
    private var set: Set<Element> = []

    init<S: Sequence>(elements: S) where S.Element == Element {
        for e in elements { append(e) }
    }

    mutating func append(_ element: Element) {
        guard !set.contains(element) else { return }
        set.insert(element)
        array.append(element)
    }

    func makeIterator() -> IndexingIterator<[Element]> { array.makeIterator() }
}

struct TranslationBar: View {
    // 当前译文
    let translated: String
    // 偏好（随写随译、目标语言等）
    @ObservedObject var prefs: LKPreferences
    // 插入文本到宿主 App 的动作
    let insertAction: (String) -> Void
    // 切换目标语言
    let switchLang: () -> Void
    // 切换到下一个系统键盘（长按可调出列表）
    let nextKeyboard: () -> Void
    // 拼音调试
    @ObservedObject var pinyin: PinyinDebugStore

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // 顶部：当前译文
            HStack(spacing: 10) {
                Button(action: nextKeyboard) {
                    Image(systemName: "globe")
                }
                Text(translated.isEmpty ? "开始输入以查看翻译…" : translated)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button(action: { UIPasteboard.general.string = translated }) {
                    Image(systemName: "doc.on.doc")
                }
                .disabled(translated.isEmpty)
            }
            // 调试：显示拼音 IME 状态与当前合成缓冲
            if pinyin.isEnabled || !pinyin.composition.isEmpty {
                Text("调试 · 拼音\(pinyin.isEnabled ? "开" : "关")\(pinyin.composition.isEmpty ? "" : " | 合成: \(pinyin.composition)")")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            // 底部：候选操作（不开 Pro，用轻量自定义）
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    Button("插入译文") { insertAction(translated) }
                        .disabled(translated.isEmpty)
                    Button(prefs.targetLanguage == .zh ? "目标: 中文" : "目标: 英文") { switchLang() }
                    Button(prefs.autoTranslateEnabled ? "随写随译: 开" : "随写随译: 关") {
                        prefs.autoTranslateEnabled.toggle()
                    }
                    Button(prefs.pinyinEnabled ? "拼音: 开" : "拼音: 关") {
                        prefs.pinyinEnabled.toggle()
                    }
                }
                .font(.footnote)
            }
        }
        .font(.callout)
        .padding(10)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
}
