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

    func testSetLastViewedItemIndexPersistsAcrossStoreReinit() async {
        let suiteName = makeIsolatedSuiteName()
        defer { clear(suiteName: suiteName) }

        let store = StoryStateStore(suiteName: suiteName)
        await store.setLastViewedItemIndex(1, profileID: "profile-3")

        let reloadedStore = StoryStateStore(suiteName: suiteName)
        let index = await reloadedStore.lastViewedItemIndex(profileID: "profile-3")
        let indices = await reloadedStore.lastViewedItemIndices()

        XCTAssertEqual(index, 1)
        XCTAssertEqual(indices["profile-3"], 1)
    }

    func testSetLastViewedItemIndexKeepsHighestValue() async {
        let suiteName = makeIsolatedSuiteName()
        defer { clear(suiteName: suiteName) }

        let store = StoryStateStore(suiteName: suiteName)
        await store.setLastViewedItemIndex(2, profileID: "profile-9")
        await store.setLastViewedItemIndex(1, profileID: "profile-9")

        let reloadedStore = StoryStateStore(suiteName: suiteName)
        let index = await reloadedStore.lastViewedItemIndex(profileID: "profile-9")

        XCTAssertEqual(index, 2)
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
