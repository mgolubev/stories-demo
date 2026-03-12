//
//  StoryStateStore.swift
//  Stories
//
//  Created by Michael Golubev on 12.03.2026.
//

import Foundation
import Combine

@MainActor
final class StoryStateStore: ObservableObject, StoryStateStoring {
    @Published private(set) var seenProfileIDs: Set<String>
    @Published private(set) var likedItemIDs: Set<String>

    private let defaults: UserDefaults
    private let seenProfilesKey = "stories.state.seenProfiles"
    private let likedItemsKey = "stories.state.likedItems"

    // Workaround for a Swift Concurrency runtime crash observed in unit tests
    // during deallocation of @MainActor classes.
    nonisolated deinit {}

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.seenProfileIDs = Set(defaults.stringArray(forKey: seenProfilesKey) ?? [])
        self.likedItemIDs = Set(defaults.stringArray(forKey: likedItemsKey) ?? [])
    }

    func isSeen(profileID: String) -> Bool {
        seenProfileIDs.contains(profileID)
    }

    func markSeen(profileID: String) {
        guard seenProfileIDs.insert(profileID).inserted else { return }
        persistSeenProfiles()
    }

    func isLiked(itemID: String) -> Bool {
        likedItemIDs.contains(itemID)
    }

    func toggleLike(itemID: String) {
        if likedItemIDs.contains(itemID) {
            likedItemIDs.remove(itemID)
        } else {
            likedItemIDs.insert(itemID)
        }
        persistLikedItems()
    }

    private func persistSeenProfiles() {
        defaults.set(Array(seenProfileIDs).sorted(), forKey: seenProfilesKey)
    }

    private func persistLikedItems() {
        defaults.set(Array(likedItemIDs).sorted(), forKey: likedItemsKey)
    }
}
