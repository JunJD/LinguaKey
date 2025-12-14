# 03 · iOS 工程与 Targets 结构（结合本项目）

关键词：Target（产物），Info.plist（元数据），Capabilities（能力），SPM（依赖）

本仓库结构（关键处）
- 主 App：`LinguaKey`（入口 `LinguaKey/LinguaKeyApp.swift:1`）
- 键盘扩展：`Lingua`（控制器 `Lingua/KeyboardViewController.swift:1`）
- 共享代码：本地包 `Shared`（如 `Shared/Sources/Shared/Translator.swift:1`）
- Xcode 工程：`LinguaKey.xcodeproj/project.pbxproj:1`

Target 与 Bundle Identifier
- 每个 Target 产出一个包（.app / .appex）
- 本项目：`LinguaKey`（App）和 `Lingua`（Keyboard Extension）
- Bundle ID 通常形如 `com.yourid.appname[.extension]`

Info.plist（配置）
- 键盘扩展的 Info：`Lingua/Info.plist:1`
  - `NSExtensionPointIdentifier = com.apple.keyboard-service`
  - `NSExtensionPrincipalClass = $(PRODUCT_MODULE_NAME).KeyboardViewController`
  - `RequestsOpenAccess = true`（允许“完全访问”，便于网络/模型）

Capabilities（能力）
- App Groups：用于 App 与扩展共享数据（UserDefaults/文件）
- Keychain Sharing：若需敏感信息共享
- Push/Background Modes 等（视需求添加）

SPM（Swift Package Manager）
- 本地包 `Shared` 已接入到 App 与键盘扩展的 Frameworks 阶段
- 参考 `LinguaKey.xcodeproj/project.pbxproj:284`（packageReferences）

构建与运行
- 运行 App 目标可直接测试 SwiftUI 的输入附件栏 Demo
- 运行扩展需在系统设置中启用键盘，并“允许完全访问”

小练习
- 给 App 与扩展都添加 App Groups 能力，并写一段跨进程共享的 `UserDefaults(suiteName:)` 读写

