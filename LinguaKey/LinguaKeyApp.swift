//
//  LinguaKeyApp.swift
//  LinguaKey
//
//  Created by junjie ding on 2025/12/14.
//

import SwiftUI
import Shared

@main
struct LinguaKeyApp: App {
    var body: some Scene {
        WindowGroup {
            // 在主 App 启动时配置 App Group，确保与扩展共享偏好
            // TODO: 将 appGroupId 替换为真实 ID，并在两个 Target 的 Capabilities 中开启
            LKPreferences.configure(appGroupId: "group.dingjunjie.linguakey")
            return ContentView()
        }
    }
}
