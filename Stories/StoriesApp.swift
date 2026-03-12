//
//  StoriesApp.swift
//  Stories
//
//  Created by Michael Golubev on 12.03.2026.
//

import SwiftUI

@main
struct StoriesApp: App {
    private let stateStore = StoryStateStore()

    var body: some Scene {
        WindowGroup {
            ContentView(stateStore: stateStore)
        }
    }
}
