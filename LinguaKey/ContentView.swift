//
//  ContentView.swift
//  LinguaKey
//
//  Created by junjie ding on 2025/12/14.
//

import SwiftUI
import Shared
struct ContentView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("设置") {
                    NavigationLink("键盘与翻译设置") {
                        SettingsView()
                    }
                }
            }
            .navigationTitle("译学键盘 Demo")
        }
    }
}

#Preview { ContentView() }
