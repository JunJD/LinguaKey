# LinguaKey · Learn

面向 React/前端 的 Swift + iOS 学习路径。每篇都是可操作的短文档，结合本仓库代码逐步实践。

- 01 · Swift 基础（从 React/TS 视角） — 见 `learn/01-swift-for-react-devs.md`
- 02 · SwiftUI vs React 心智模型 — 见 `learn/02-swiftui-for-react-devs.md`
- 03 · iOS 工程与 Targets 结构 — 见 `learn/03-ios-project-structure.md`
- 04 · 自定义键盘扩展入门 — 见 `learn/04-custom-keyboard-extension.md`
- 05 · InputAccessory / 键盘上方工具栏 — 见 `learn/05-input-accessory-view.md`
- 06 · SPM 与 Shared 模块共用 — 见 `learn/06-spm-and-sharing.md`

动手路径（建议顺序）
1) 读 01 与 02，理解 Swift 与 SwiftUI 的最小心智模型
2) 读 03，认识本项目的多 Target 结构
3) 读 05，在 App 里先做“边写边译”的输入附件栏
4) 读 04，把同样能力搬到键盘扩展（注意权限与 API 限制）
5) 读 06，把翻译逻辑放在 Shared，供 App 与扩展共用

本项目中对应文件（查阅实例）：
- App 入口：`LinguaKey/LinguaKeyApp.swift`
- Demo 页面：`LinguaKey/TranslatorDemoView.swift`
- 键盘扩展：`Lingua/KeyboardViewController.swift`
- 键盘 Info.plist（完全访问）：`Lingua/Info.plist`
- Shared 包（假翻译器）：`Shared/Sources/Shared/Translator.swift`

