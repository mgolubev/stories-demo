//
//  ContentView.swift
//  Stories
//
//  Created by Michael Golubev on 12.03.2026.
//

import SwiftUI

struct ContentView: View {
    private let repository = DemoStoryRepository()
    private let stateStore: StoryStateStore

    init(stateStore: StoryStateStore) {
        self.stateStore = stateStore
    }

    var body: some View {
        StoryListView(
            repository: repository,
            stateStore: stateStore
        )
    }
}
