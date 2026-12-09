//
//  ContentView.swift
//  tetris
//
//  Created by Dmitrii Chizha on 09.12.2026.
//

import SwiftUI
import TetrisKit

struct ContentView: View {
    @State private var session = GameSession()
    var body: some View {
        Text("Тетрис")
            .onAppear {
                session?.newGame()
            }
    }
}

#Preview {
    ContentView()
}
