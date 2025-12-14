//
//  ContentView.swift
//  LinguaKey
//
//  Created by junjie ding on 2025/12/14.
//

import SwiftUI
struct ContentView: View {
    var body: some View {
        NavigationStack {
            TranslatorDemoView()
                .navigationTitle("译学键盘 Demo")
        }
    }
}

#Preview { ContentView() }
