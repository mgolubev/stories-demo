import XCTest
@testable import Stories

final class StoryStateStoreTests: XCTestCase {
    func testMarkSeenPersistsAcrossStoreReinit() async {
        let suiteName = makeIsolatedSuiteName()
        defer { clear(suiteName: suiteName) }

        let store = StoryStateStore(suiteName: suiteName)
        await store.markSeen(profileID: "profile-1")

        let reloadedStore = StoryStateStore(suiteName: suiteName)
        let isSeen = await reloadedStore.isSeen(profileID: "profile-1")
        let seenIDs = await reloadedStore.seenProfileIDs()
        XCTAssertTrue(isSeen)
        XCTAssertEqual(seenIDs, Set(["profile-1"]))
    }

    func testToggleLikePersistsAcrossStoreReinit() async {
        let suiteName = makeIsolatedSuiteName()
        defer { clear(suiteName: suiteName) }

        let store = StoryStateStore(suiteName: suiteName)
        await store.toggleLike(itemID: "item-42")

        let reloadedStore = StoryStateStore(suiteName: suiteName)
        let isLiked = await reloadedStore.isLiked(itemID: "item-42")
        let likedIDs = await reloadedStore.likedItemIDs()
        XCTAssertTrue(isLiked)
        XCTAssertEqual(likedIDs, Set(["item-42"]))
    }

    func testToggleLikeOffRemovesPersistedValue() async {
        let suiteName = makeIsolatedSuiteName()
        defer { clear(suiteName: suiteName) }

        let store = StoryStateStore(suiteName: suiteName)
        await store.toggleLike(itemID: "item-42")
        await store.toggleLike(itemID: "item-42")

        let reloadedStore = StoryStateStore(suiteName: suiteName)
        let isLiked = await reloadedStore.isLiked(itemID: "item-42")
        let likedIDs = await reloadedStore.likedItemIDs()
        XCTAssertFalse(isLiked)
        XCTAssertTrue(likedIDs.isEmpty)
    }

    private func makeIsolatedSuiteName() -> String {
        let suiteName = "StoriesTests.\(UUID().uuidString)"
        guard UserDefaults(suiteName: suiteName) != nil else {
            fatalError("Failed to create isolated UserDefaults suite")
        }
        clear(suiteName: suiteName)
        return suiteName
    }

    private func clear(suiteName: String) {
        guard let defaults = UserDefaults(suiteName: suiteName) else { return }
        defaults.removePersistentDomain(forName: suiteName)
    }
}
