//
//  StoryStateStore.swift
//  Stories
//
//  Created by Michael Golubev on 12.03.2026.
//

import Foundation

actor StoryStateStore: StoryStateStoring {
    private var seenProfileIDsStorage: Set<String>
    private var likedItemIDsStorage: Set<String>

    private let defaults: UserDefaults
    private let seenProfilesKey = "stories.state.seenProfiles"
    private let likedItemsKey = "stories.state.likedItems"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.seenProfileIDsStorage = Set(defaults.stringArray(forKey: seenProfilesKey) ?? [])
        self.likedItemIDsStorage = Set(defaults.stringArray(forKey: likedItemsKey) ?? [])
    }

    init(suiteName: String) {
        self.init(defaults: UserDefaults(suiteName: suiteName) ?? .standard)
    }

    func seenProfileIDs() async -> Set<String> {
        seenProfileIDsStorage
    }

    func likedItemIDs() async -> Set<String> {
        likedItemIDsStorage
    }

    func isSeen(profileID: String) async -> Bool {
        seenProfileIDsStorage.contains(profileID)
    }

    func markSeen(profileID: String) async {
        guard seenProfileIDsStorage.insert(profileID).inserted else { return }
        persistSeenProfiles()
    }

    func isLiked(itemID: String) async -> Bool {
        likedItemIDsStorage.contains(itemID)
    }

    func toggleLike(itemID: String) async {
        if likedItemIDsStorage.contains(itemID) {
            likedItemIDsStorage.remove(itemID)
        } else {
            likedItemIDsStorage.insert(itemID)
        }
        persistLikedItems()
    }

    private func persistSeenProfiles() {
        defaults.set(Array(seenProfileIDsStorage).sorted(), forKey: seenProfilesKey)
    }

    private func persistLikedItems() {
        defaults.set(Array(likedItemIDsStorage).sorted(), forKey: likedItemsKey)
    }
}
