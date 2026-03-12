import Foundation
@testable import Stories

@MainActor
final class StoryStateStoreMock: StoryStateStoring {
    var seenProfileIDs: Set<String>
    var likedItemIDs: Set<String>

    init(
        seenProfileIDs: Set<String> = [],
        likedItemIDs: Set<String> = []
    ) {
        self.seenProfileIDs = seenProfileIDs
        self.likedItemIDs = likedItemIDs
    }

    func isSeen(profileID: String) -> Bool {
        seenProfileIDs.contains(profileID)
    }

    func markSeen(profileID: String) {
        seenProfileIDs.insert(profileID)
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
    }
}

@MainActor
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
