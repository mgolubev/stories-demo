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
    private var lastViewedItemIndicesStorage: [String: Int]

    private let defaults: UserDefaults
    private let seenProfilesKey = "stories.state.seenProfiles"
    private let likedItemsKey = "stories.state.likedItems"
    private let lastViewedItemsKey = "stories.state.lastViewedItems"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.seenProfileIDsStorage = Set(defaults.stringArray(forKey: seenProfilesKey) ?? [])
        self.likedItemIDsStorage = Set(defaults.stringArray(forKey: likedItemsKey) ?? [])
        self.lastViewedItemIndicesStorage = Self.decodeLastViewedItemIndices(from: defaults, key: lastViewedItemsKey)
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

    func lastViewedItemIndices() async -> [String: Int] {
        lastViewedItemIndicesStorage
    }

    func isSeen(profileID: String) async -> Bool {
        seenProfileIDsStorage.contains(profileID)
    }

    func markSeen(profileID: String) async {
        guard seenProfileIDsStorage.insert(profileID).inserted else { return }
        persistSeenProfiles()
    }

    func lastViewedItemIndex(profileID: String) async -> Int? {
        lastViewedItemIndicesStorage[profileID]
    }

    func setLastViewedItemIndex(_ index: Int, profileID: String) async {
        guard index >= 0 else { return }

        let currentIndex = lastViewedItemIndicesStorage[profileID] ?? -1
        guard index > currentIndex else { return }

        lastViewedItemIndicesStorage[profileID] = index
        persistLastViewedItems()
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

    private func persistLastViewedItems() {
        defaults.set(lastViewedItemIndicesStorage, forKey: lastViewedItemsKey)
    }

    private static func decodeLastViewedItemIndices(from defaults: UserDefaults, key: String) -> [String: Int] {
        guard let rawDictionary = defaults.dictionary(forKey: key) else {
            return [:]
        }

        return rawDictionary.reduce(into: [:]) { partialResult, pair in
            if let value = pair.value as? Int {
                partialResult[pair.key] = value
            } else if let value = pair.value as? NSNumber {
                partialResult[pair.key] = value.intValue
            }
        }
    }
}
