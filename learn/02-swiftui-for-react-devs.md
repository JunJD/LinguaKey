# 02 · SwiftUI vs React（心智模型对照）

一句话：SwiftUI = 声明式 UI（像 React），视图是“数据函数”。

核心映射
- View 组件：`struct MyView: View { var body: some View { ... } }`（值类型，轻量）
- JSX vs SwiftUI DSL：修饰器 `.padding().background()` 类似链式 props/样式
- 状态：`@State` ≈ `useState`；`@Binding` ≈ 受控组件双向绑定
- 数据源：`@ObservedObject`/`@StateObject` ≈ 组件状态容器；`@EnvironmentObject` ≈ Context
- 副作用：`.task {}`、`.onAppear {}`、`.onChange(of:) {}` ≈ `useEffect`
- 列表：`List { ForEach(items) { ... } }` ≈ React 列表渲染
- 导航：`NavigationStack` + `NavigationLink` ≈ React Router（声明式）

最小示例（对照 React）
```swift
struct CounterView: View {
  @State private var n = 0
  var body: some View {
    VStack { Text("count: \(n)"); Button("+1") { n += 1 } }
    .padding()
  }
}
```

本项目中的 SwiftUI 示例
- 输入附件栏（键盘上方工具栏）：`LinguaKey/TranslatorDemoView.swift:1`
  - 使用 `.toolbar(.visible, for: .keyboard)` + `ToolbarItem(placement: .keyboard)`
  - `@State` 管理输入与译文，`onChange(of:)` 做防抖

布局心法
- `HStack`/`VStack`/`ZStack` ≈ 横向/纵向/层叠布局（类比 Flex Row/Column + 绝对定位）
- 修饰器顺序重要（先后影响布局/样式）
- 视图是值：每次渲染都是新值，系统负责 diff/更新

调试与预览
- `#Preview` 可以本地渲染视图（Xcode 预览）
- `print()`/`NSLog()` 输出到控制台

小练习
- 在 `TranslatorDemoView` 里添加一个语言切换 `Picker`（en → zh / zh → en）
- 把选择传给 `LKTranslator.shared.translate(_:from:to:)`

