import SwiftUI
import Shared

struct TranslatorDemoView: View {
    @State private var text: String = ""
    @State private var translated: String = ""
    @State private var pendingTask: Task<Void, Never>? = nil
    @ObservedObject private var prefs = LKPreferences.shared // 使用与扩展共享的偏好

    var body: some View {
        VStack(spacing: 12) {
            Text("译学键盘 · 边写边译（示例）")
                .font(.headline)
            TextEditor(text: $text)
                .textInputAutocapitalization(.none)
                .autocorrectionDisabled()
                .frame(maxHeight: 200)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(.secondary))
                .onChange(of: text, perform: { newValue in
                    if prefs.autoTranslateEnabled { debounceTranslate(newValue) }
                })

            Spacer()
        }
        .padding()
        .toolbar {
            ToolbarItem(placement: .keyboard) {
                HStack(spacing: 8) {
                    Image(systemName: "globe")
                    Text(translated.isEmpty ? "开始输入以查看翻译…" : translated)
                        .lineLimit(2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Button(action: { UIPasteboard.general.string = translated }) {
                        Image(systemName: "doc.on.doc")
                    }
                    .disabled(translated.isEmpty)
                }
                .font(.callout)
                .padding(10)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private func debounceTranslate(_ value: String) {
        pendingTask?.cancel()
        pendingTask = Task { [value] in
            try? await Task.sleep(nanoseconds: 250_000_000)
            if Task.isCancelled { return }
            let result = try? await LKTranslator.shared.translate(value, from: .auto, to: prefs.targetLanguage)
            await MainActor.run { translated = result ?? "" }
        }
    }
}

#Preview { TranslatorDemoView() }
