# 05 · InputAccessory / 键盘上方工具栏

SwiftUI 里无需直接触摸 UIKit 的 `inputAccessoryView`，而是用：

关键 API
- `.toolbar(.visible, for: .keyboard)`
- `ToolbarItem(placement: .keyboard) { ... }`

项目示例
- 参见：`LinguaKey/TranslatorDemoView.swift:1`
- 思路：对 `TextEditor` 的 `text` 做 `onChange` 防抖，调用 `LKTranslator.shared.translate`，把结果放到键盘工具栏里展示

最小代码
```swift
@State private var text = ""
@State private var translated = ""

var body: some View {
  TextEditor(text: $text)
    .onChange(of: text) { _, v in debounceTranslate(v) }
    .toolbar(.visible, for: .keyboard)
    .toolbar {
      ToolbarItem(placement: .keyboard) {
        HStack { Image(systemName: "globe"); Text(translated) }
      }
    }
}
```

和 UIKit 的差异
- UIKit 方案需要自定义 `inputAccessoryView` 或 `inputAccessoryViewController`
- SwiftUI 的 `.toolbar(placement: .keyboard)` 更轻、更符合声明式风格

小练习
- 给工具栏增加“复制译文”按钮与“目标语言”选择器
- 用 `.animation(.default, value: translated)` 增强过渡

