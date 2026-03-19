import Foundation
@testable import Stories

actor StoryStateStoreMock: StoryStateStoring {
    private var seenProfileIDsStorage: Set<String>
    private var likedItemIDsStorage: Set<String>
    private var lastViewedItemIndicesStorage: [String: Int]

    init(
        seenProfileIDs: Set<String> = [],
        likedItemIDs: Set<String> = [],
        lastViewedItemIndices: [String: Int] = [:]
    ) {
        self.seenProfileIDsStorage = seenProfileIDs
        self.likedItemIDsStorage = likedItemIDs
        self.lastViewedItemIndicesStorage = lastViewedItemIndices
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
        seenProfileIDsStorage.insert(profileID)
    }

    func lastViewedItemIndex(profileID: String) async -> Int? {
        lastViewedItemIndicesStorage[profileID]
    }

    func setLastViewedItemIndex(_ index: Int, profileID: String) async {
        guard index >= 0 else { return }
        let currentIndex = lastViewedItemIndicesStorage[profileID] ?? -1
        guard index > currentIndex else { return }
        lastViewedItemIndicesStorage[profileID] = index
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
    }
}

final class StoryRepositorySpy: StoryRepository {
    private(set) var calls: [(page: Int, pageSize: Int)] = []
    private let pageBuilder: (Int, Int) -> [StoryListEntry]

    init(pageBuilder: @escaping (Int, Int) -> [StoryListEntry]) {
        self.pageBuilder = pageBuilder
    }

    func fetchPage(page: Int, pageSize: Int) async -> [StoryListEntry] {
        calls.append((page: page, pageSize: pageSize))
        return pageBuilder(page, pageSize)
    }
}

enum StoryTestFactory {
    static func entry(index: Int, itemCount: Int = 1) -> StoryListEntry {
        let profileID = "profile-\(index)"
        let items = (0..<itemCount).map { itemIndex in
            StoryItem(
                id: "\(profileID)-item-\(itemIndex)",
                imageURL: URL(string: "https://example.com/\(profileID)-\(itemIndex).jpg")!,
                postedAtLabel: "\(itemIndex + 1)h"
            )
        }

        return StoryListEntry(
            id: "entry-\(index)",
            profile: StoryProfile(
                id: profileID,
                username: "user\(index)",
                avatarURL: URL(string: "https://example.com/\(profileID)-avatar.jpg")!,
                items: items
            )
        )
    }
}
