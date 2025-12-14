# 01 · Swift 基础（React/TS 视角）

目标：把 Swift 放进你熟悉的 React/TypeScript 心智模型里，写得出小功能即可。

核心映射
- 常量/变量：`let` = const，`var` = let（可变）
- 类型：`String`, `Int`, `Double`, `Bool`；数组 `[]` → `Array<T>`/`[T]`；字典 `{}` → `[Key: Value]`
- 可选值 Optional：`T?` 像 `T | undefined`；使用前需要“拆箱”
- 结构体 vs 类：`struct` 值语义（默认拷贝），`class` 引用语义（引用计数）
- 协议 protocol ≈ TypeScript interface；通过扩展 extension 附加能力
- 错误处理：`throws`/`try`/`do-catch`；不是异常乱飞，默认显式处理
- 闭包 closure ≈ 箭头函数；`{ (x: Int) -> Int in x * 2 }`
- 泛型与约束：`func f<T: Sequence>(_ s: T) {}` 像 TS 的泛型 + extends

最小例子
```swift
let a: Int = 1
var b = 2 // 类型推断为 Int
b += a

let names: [String] = ["Alice", "Bob"]
let map: [String: Int] = ["a": 1, "b": 2]

struct User { let id: Int; var name: String }
var u = User(id: 1, name: "Lee")
u.name = "Li" // struct 可变字段需要 var

protocol Greeter { func greet() -> String }
extension User: Greeter { func greet() -> String { "Hi, \(name)" } }
```

Optional（重中之重）
```swift
let s: String? = Bool.random() ? "ok" : nil

// 1) if let 解包
if let v = s { print(v.count) } else { print("empty") }

// 2) ?? 提供默认
print((s ?? "").uppercased())

// 3) 可选链
struct Box { var inner: String? }
let box: Box? = Box(inner: "x")
print(box?.inner?.count ?? 0)
```

控制流与模式匹配
```swift
let x = 3
switch x {
case 0: print("zero")
case 1...5: print("1-5")
default: print("other")
}
```

函数/闭包与高阶函数
```swift
func add(_ a: Int, _ b: Int) -> Int { a + b }
let inc: (Int) -> Int = { $0 + 1 }
[1,2,3].map(inc).filter { $0 > 2 }
```

错误处理与结果
```swift
enum NetError: Error { case badStatus }

func fetch() throws -> String { throw NetError.badStatus }

do {
  _ = try fetch()
} catch { print("error: \(error)") }
```

并发（和 JS async/await 类似）
```swift
actor Counter { var value = 0; func inc() { value += 1 } }

func work() async throws -> Int {
  try await Task.sleep(nanoseconds: 100_000_000)
  return 42
}
```

和 TypeScript 的差异点
- 值语义普遍：`struct`, `enum` 默认是值拷贝，避免隐式共享可变状态
- `enum` 很强：带关联值 + 模式匹配
- 可见性：`public`, `internal`(默认), `private`, `fileprivate`
- Foundation 提供大量日常 API（日期、字符串、URL、JSON 编解码）

和本仓库关联
- 语言示例：`Shared/Sources/Shared/Translator.swift:1`（actor, async）
- App 视图：`LinguaKey/TranslatorDemoView.swift:1`（闭包、状态）
- 键盘控制器：`Lingua/KeyboardViewController.swift:1`（UIKit + async 调用）

小练习
- 写一个 `normalize(_:) -> String`：去掉多余空格并小写化
- 在 `Translator.swift` 中调用它，让翻译结果更规整

