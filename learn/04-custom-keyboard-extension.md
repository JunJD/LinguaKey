# 04 · 自定义键盘扩展（UIInputViewController）

目标：理解键盘扩展的基本构成，能显示 UI、读写输入，并与 Shared 交互。

入口类
- 继承：`UIInputViewController`
- 本项目：`Lingua/KeyboardViewController.swift:1`

与系统交互
- `textDocumentProxy`：与宿主 App 的文本输入交互
  - 读：`documentContextBeforeInput`、`documentContextAfterInput`
  - 写：`insertText(_:)`、`deleteBackward()`
- “下一键盘”按钮：必须提供，用于切换系统/第三方键盘
  - 示例：`handleInputModeList(from:with:)`

UI 构建
- 你可以用自动布局在 `self.view` 里添加自定义视图
- 本项目加了一个“顶部翻译栏”：
  - `setupTopBar()` 创建一个半透明容器 + `UILabel`
  - `textDidChange` 时调用 `refreshTranslation()`，读取上下文并防抖翻译

权限与限制
- 默认“受限访问”下，扩展不能访问网络/共享容器等
- 若需要联网或与 App 通信：`RequestsOpenAccess = true`（`Lingua/Info.plist:15` 已开启）
- 注意隐私弹窗描述与上架合规（声明不收集敏感输入等）

最小按键输入（待你动手）
```swift
let key = UIButton(type: .system)
key.setTitle("A", for: .normal)
key.addAction(UIAction { [weak self] _ in
  self?.textDocumentProxy.insertText("A")
}, for: .touchUpInside)
```

小练习
- 添加一行最小按键：字母、空格、退格
- 组合 `refreshTranslation()`，实现“边写边译”闭环

