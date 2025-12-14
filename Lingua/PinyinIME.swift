import Foundation
import KeyboardKit
import Combine
import SwiftUI

/// 抽象出“拼音 -> 汉字候选”的提供器，便于后续替换为你的词库/服务。
protocol PinyinCandidateProvider {
    func candidates(for syllable: String) -> [String]
    var allKeys: [String] { get }
}

/// 一个极简内置词表，只为演示；后续请替换为完整简体拼音词库。
final class StaticPinyinProvider: PinyinCandidateProvider {
    private let dict: [String: [String]] = [
        "ni": ["你", "妮", "尼"],
        "hao": ["好", "号", "浩"],
        "wo": ["我"],
        "men": ["们"],
        "de": ["的", "得", "地"],
        "zhong": ["中", "钟", "忠"],
        "guo": ["国", "过", "果"],
        "shi": ["是", "时", "市"],
        "ma": ["吗", "嘛", "吗"],
        "zao": ["早"],
        "shang": ["上"],
        "an": ["安"],
        "xie": ["谢", "些"],
        "shen": ["深", "身", "神"],
        "me": ["么", "麽"],
        "ai": ["爱"],
        "le": ["了", "乐"]
    ]

    func candidates(for syllable: String) -> [String] {
        dict[syllable.lowercased()] ?? []
    }

    var allKeys: [String] { Array(dict.keys) }
}

/// 简体拼音输入的动作处理器：拦截字母/空格/退格，维护“拼音合成缓冲区”，
/// 动态更新 QuickType 候选，空格/回车提交候选。
final class PinyinActionHandler: KeyboardAction.StandardActionHandler {

    private let isEnabled: () -> Bool
    private let provider: PinyinCandidateProvider
    private let debug: PinyinDebugStore

    private(set) var composition: String = ""

    var hasComposition: Bool { !composition.isEmpty }
    var isActive: Bool { isEnabled() }

    init(controller: KeyboardController,
         isPinyinEnabled: @escaping () -> Bool,
         provider: PinyinCandidateProvider,
         debug: PinyinDebugStore) {
        self.isEnabled = isPinyinEnabled
        self.provider = provider
        self.debug = debug
        super.init(controller: controller)
        self.debug.isEnabled = isPinyinEnabled()
        self.debug.composition = ""
    }

    // MARK: - Overrides
    override func handle(_ gesture: Keyboard.Gesture, on action: KeyboardAction) {
        guard isActive else {
            super.handle(gesture, on: action)
            return
        }

        debug.isEnabled = isActive
        switch action {
        case .character(let char):
            // 仅拦截 a-z 和 '（不区分大小写）。其它字符交给默认逻辑。
            if char.count == 1, let scalar = char.unicodeScalars.first,
               CharacterSet.letters.contains(scalar) || char == "'" {
                if gesture == .release { appendToComposition(char.lowercased()) }
                return // 吞掉默认行为（不把字母插入宿主 App）
            } else if hasComposition {
                // 若有拼音正在合成，遇到标点等：先提交候选，再交给默认逻辑
                if gesture == .release { commitTopCandidateIfAny() }
                super.handle(gesture, on: action)
                return
            }
            super.handle(gesture, on: action)

        case .backspace:
            if hasComposition {
                if gesture == .press { popComposition() }
                return // 不删除宿主文本
            }
            super.handle(gesture, on: action)

        case .space:
            if hasComposition {
                if gesture == .release { commitTopCandidateIfAny(insertTrailingSpace: true) }
                return // 避免默认再插入空格
            }
            super.handle(gesture, on: action)

        case .primary(_):
            if hasComposition {
                if gesture == .release { commitTopCandidateIfAny(); keyboardController?.insertText("\n") }
                return
            }
            super.handle(gesture, on: action)

        default:
            super.handle(gesture, on: action)
        }
    }

    override func handle(_ suggestion: Autocomplete.Suggestion) {
        guard isActive, hasComposition else {
            super.handle(suggestion)
            return
        }
        // 在有合成缓冲时，直接插入候选并清空缓冲与候选栏
        keyboardController?.insertText(suggestion.text)
        composition.removeAll()
        debug.composition = ""
        autocompleteContext.suggestions = []
    }

    // MARK: - Composition & Candidates
    private func appendToComposition(_ s: String) {
        composition.append(contentsOf: s)
        updateSuggestions()
        debug.composition = composition
    }

    private func popComposition() {
        _ = composition.popLast()
        updateSuggestions()
        debug.composition = composition
    }

    private func commitTopCandidateIfAny(insertTrailingSpace: Bool = false) {
        let top = currentCandidates().first ?? composition
        if !top.isEmpty { keyboardController?.insertText(top) }
        if insertTrailingSpace { keyboardController?.insertText(" ") }
        composition.removeAll()
        debug.composition = ""
        autocompleteContext.suggestions = []
    }

    private func updateSuggestions() {
        guard !composition.isEmpty else {
            autocompleteContext.suggestions = []
            return
        }
        let cands = currentCandidates()
        let suggestions = cands.prefix(5).map { Autocomplete.Suggestion(text: $0) }
        autocompleteContext.suggestions = suggestions
    }

    private func currentCandidates() -> [String] {
        // 1) 完全匹配单音节
        var result = provider.candidates(for: composition)

        // 2) 贪心切分为多音节（按词表键做最长匹配），拼接各音节 top 候选
        if result.isEmpty {
            let keys = Set(provider.allKeys)
            var parts: [String] = []
            var idx = composition.startIndex
            while idx < composition.endIndex {
                var found: String? = nil
                var j = composition.endIndex
                while j > idx {
                    let sub = String(composition[idx..<j])
                    if keys.contains(sub) { found = sub; break }
                    j = composition.index(before: j)
                }
                if let syll = found {
                    parts.append(syll)
                    idx = j
                } else {
                    // 无法切分：放弃合成
                    parts.removeAll(); break
                }
            }
            if !parts.isEmpty {
                let joinedTop = parts.map { provider.candidates(for: $0).first ?? $0 }.joined()
                if !joinedTop.isEmpty { result.insert(joinedTop, at: 0) }
            }
        }

        // 3) 兜底：返回原拼音
        if result.isEmpty { result = [composition] }
        return Array(LinkedHashSet(elements: result))
    }
}

final class PinyinDebugStore: ObservableObject {
    @Published var isEnabled: Bool = false
    @Published var composition: String = ""
}

// 有序去重集合
private struct LinkedHashSet<Element: Hashable>: Sequence {
    private var array: [Element] = []
    private var set: Set<Element> = []
    init<S: Sequence>(elements: S) where S.Element == Element { for e in elements { append(e) } }
    mutating func append(_ element: Element) { if set.insert(element).inserted { array.append(element) } }
    func makeIterator() -> IndexingIterator<[Element]> { array.makeIterator() }
}
