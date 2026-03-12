import Foundation
@testable import Stories

actor StoryStateStoreMock: StoryStateStoring {
    private var seenProfileIDsStorage: Set<String>
    private var likedItemIDsStorage: Set<String>

    init(
        seenProfileIDs: Set<String> = [],
        likedItemIDs: Set<String> = []
    ) {
        self.seenProfileIDsStorage = seenProfileIDs
        self.likedItemIDsStorage = likedItemIDs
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
        seenProfileIDsStorage.insert(profileID)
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
