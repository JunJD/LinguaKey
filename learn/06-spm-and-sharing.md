# 06 · SPM 与 Shared 模块共用

目标：用 Swift Package Manager 在 App 与扩展之间共享纯逻辑代码。

为什么用 SPM
- Xcode 原生支持，适用于多 Target 共享
- 扩展常受沙盒限制，建议把 UI 以外的逻辑抽到包里（便于复用与测试）

本项目现状
- 本地包：`Shared/Package.swift:1`
- 产物：`.library(name: "Shared", targets: ["Shared"])`
- 入口示例：`Shared/Sources/Shared/Translator.swift:1`（`actor` + `async`）
- App 与扩展均已链接该包（见 `LinguaKey.xcodeproj/project.pbxproj:284`）

在 App/扩展中使用
```swift
import Shared

let text = "Hello"
let zh = try await LKTranslator.shared.translate(text, from: .auto, to: .zh)
```

包内注意事项（供扩展复用）
- 避免引用不可用的框架（如 UIKit/AppKit），保持纯粹的 Foundation/Swift 逻辑
- 谨慎使用文件 IO/网络，在扩展中需要“完全访问”或走 App 代理通信

小练习
- 在 Shared 中添加一个可配置的语言检测（假实现即可），再在 App/扩展里打通配置项

