//
//  tetrisApp.swift
//  tetris
//
//  Created by Dmitrii Chizha on 09.12.2026.
//

import SwiftUI
import TetrisKit

@main
struct tetrisApp: App {
    var body: some Scene {
        WindowGroup {
            TetrisScreen().ignoresSafeArea()
        }
    }
}

private struct TetrisScreen: UIViewRepresentable {
    func makeUIView(context: Context) -> TetrisUIView {
        TetrisUIView()
    }

    func updateUIView(_ uiView: TetrisUIView, context: Context) {}
}
