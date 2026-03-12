import XCTest
@testable import Stories

@MainActor
final class StoryStateStoreTests: XCTestCase {
    func testMarkSeenPersistsAcrossStoreReinit() {
        let context = makeIsolatedDefaults()
        defer { clear(suiteName: context.suiteName) }

        let store = StoryStateStore(defaults: context.defaults)
        store.markSeen(profileID: "profile-1")

        let reloadedStore = StoryStateStore(defaults: context.defaults)
        XCTAssertTrue(reloadedStore.isSeen(profileID: "profile-1"))
        XCTAssertEqual(reloadedStore.seenProfileIDs, Set(["profile-1"]))
    }

    func testToggleLikePersistsAcrossStoreReinit() {
        let context = makeIsolatedDefaults()
        defer { clear(suiteName: context.suiteName) }

        let store = StoryStateStore(defaults: context.defaults)
        store.toggleLike(itemID: "item-42")

        let reloadedStore = StoryStateStore(defaults: context.defaults)
        XCTAssertTrue(reloadedStore.isLiked(itemID: "item-42"))
        XCTAssertEqual(reloadedStore.likedItemIDs, Set(["item-42"]))
    }

    func testToggleLikeOffRemovesPersistedValue() {
        let context = makeIsolatedDefaults()
        defer { clear(suiteName: context.suiteName) }

        let store = StoryStateStore(defaults: context.defaults)
        store.toggleLike(itemID: "item-42")
        store.toggleLike(itemID: "item-42")

        let reloadedStore = StoryStateStore(defaults: context.defaults)
        XCTAssertFalse(reloadedStore.isLiked(itemID: "item-42"))
        XCTAssertTrue(reloadedStore.likedItemIDs.isEmpty)
    }

    private func makeIsolatedDefaults() -> (suiteName: String, defaults: UserDefaults) {
        let suiteName = "StoriesTests.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suiteName) else {
            fatalError("Failed to create isolated UserDefaults suite")
        }
        clear(suiteName: suiteName)
        return (suiteName, defaults)
    }

    private func clear(suiteName: String) {
        guard let defaults = UserDefaults(suiteName: suiteName) else { return }
        defaults.removePersistentDomain(forName: suiteName)
    }
}
