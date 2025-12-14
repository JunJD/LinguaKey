import SwiftUI
import Shared

// MARK: - 主 App 设置页面（中文注释）
// 说明：不开启 KeyboardKit Pro，这里提供我们自己的设置项，
// 通过 App Group 与键盘扩展共享。

struct SettingsView: View {
    @ObservedObject var prefs = LKPreferences.shared

    var body: some View {
        Form {
            Section(header: Text("翻译设置")) {
                Toggle("随写随译", isOn: $prefs.autoTranslateEnabled)

                Picker("目标语言", selection: $prefs.targetLanguage) {
                    Text("中文").tag(LKLanguage.zh)
                    Text("英文").tag(LKLanguage.en)
                }
                .pickerStyle(.segmented)
            }

            Section(header: Text("外观与反馈")) {
                Picker("主题样式", selection: $prefs.theme) {
                    Text("跟随系统").tag(LKTheme.system)
                    Text("浅色").tag(LKTheme.light)
                    Text("深色").tag(LKTheme.dark)
                    Text("高对比").tag(LKTheme.highContrast)
                }
                Toggle("触感反馈", isOn: $prefs.hapticsEnabled)
            }

            Section(footer: Text("注意：要让键盘联网翻译，请到 设置 > 通用 > 键盘 > 键盘 > 译学键盘 中开启“允许完全访问”。")) {
                EmptyView()
            }
        }
        .navigationTitle("设置")
    }
}

#Preview { SettingsView() }

