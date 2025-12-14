import Foundation
import Combine

// MARK: - 偏好设置（App 与 键盘扩展 共享）
// 使用 App Group 保存用户设置，使主 App 与键盘扩展读写同一份偏好。

public enum LKTheme: String, CaseIterable, Codable {
    // 主题风格（不开启 KeyboardKit Pro 的主题引擎，采用轻量样式方案）
    case system   // 跟随系统
    case light    // 浅色
    case dark     // 深色
    case highContrast // 高对比度（例如更深的按钮与文本对比）
}

public final class LKPreferences: ObservableObject {
    // 单例，便于全局访问
    public static let shared = LKPreferences()

    // 指定使用的 UserDefaults 存储，默认 .standard；调用 configure(appGroupId:) 后切换为 App Group。
    private static var store: UserDefaults = .standard

    // 供 App 与扩展在启动时调用，传入 App Group ID
    // - 若传入为空或创建失败，将自动回退到 .standard，便于开发调试。
    public static func configure(appGroupId: String?) {
        if let id = appGroupId, let suite = UserDefaults(suiteName: id) {
            store = suite
        } else {
            store = .standard
        }
    }

    // MARK: - 可观察属性（变更自动持久化）

    @Published public var autoTranslateEnabled: Bool {
        didSet { Self.store.set(autoTranslateEnabled, forKey: Key.autoTranslate) }
    }

    @Published public var targetLanguage: LKLanguage {
        didSet { Self.store.set(targetLanguage.rawValue, forKey: Key.targetLanguage) }
    }

    @Published public var theme: LKTheme {
        didSet { Self.store.set(theme.rawValue, forKey: Key.theme) }
    }

    @Published public var hapticsEnabled: Bool {
        didSet { Self.store.set(hapticsEnabled, forKey: Key.haptics) }
    }

    // 是否启用内置简体拼音
    @Published public var pinyinEnabled: Bool {
        didSet { Self.store.set(pinyinEnabled, forKey: Key.pinyin) }
    }

    // MARK: - 初始化（从存储读取初值）
    public init() {
        autoTranslateEnabled = Self.store.object(forKey: Key.autoTranslate) as? Bool ?? true
        if let raw = Self.store.string(forKey: Key.targetLanguage), let lang = LKLanguage(rawValue: raw) {
            targetLanguage = lang
        } else {
            targetLanguage = .zh
        }
        if let raw = Self.store.string(forKey: Key.theme), let t = LKTheme(rawValue: raw) {
            theme = t
        } else {
            theme = .system
        }
        hapticsEnabled = Self.store.object(forKey: Key.haptics) as? Bool ?? true
        pinyinEnabled = Self.store.object(forKey: Key.pinyin) as? Bool ?? true
    }

    // MARK: - Key 定义
    private enum Key {
        static let autoTranslate = "lk.autoTranslate"
        static let targetLanguage = "lk.targetLanguage"
        static let theme = "lk.theme"
        static let haptics = "lk.haptics"
        static let pinyin = "lk.pinyin"
    }
}
