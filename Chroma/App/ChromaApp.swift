//
//  ChromaApp.swift
//  Chroma
//
//  Created by Евгения Максимова on 21.12.2025.
//

import SwiftUI

@main
struct ChromaApp: App {
    var body: some Scene {
        WindowGroup {
            HomeView()
                .preferredColorScheme(.dark)
        }
    }
}
