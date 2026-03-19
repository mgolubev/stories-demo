import XCTest
@testable import Stories

@MainActor
final class StoryViewerViewModelTests: XCTestCase {
    func testInitClampsStartIndexBelowZeroToZero() {
        let stateStore = StoryStateStoreMock()
        let entries = [StoryTestFactory.entry(index: 0), StoryTestFactory.entry(index: 1)]
        let viewModel = StoryViewerViewModel(entries: entries, startIndex: -5, stateStore: stateStore)

        XCTAssertEqual(viewModel.currentEntryIndex, 0)
    }

    func testInitClampsStartIndexAboveUpperBoundToLastEntry() {
        let stateStore = StoryStateStoreMock()
        let entries = [StoryTestFactory.entry(index: 0), StoryTestFactory.entry(index: 1)]
        let viewModel = StoryViewerViewModel(entries: entries, startIndex: 100, stateStore: stateStore)

        XCTAssertEqual(viewModel.currentEntryIndex, 1)
    }

    func testEmptyEntriesKeepsSafeStateAndDoesNotDismissOnTick() {
        let stateStore = StoryStateStoreMock()
        let viewModel = StoryViewerViewModel(entries: [], startIndex: 0, stateStore: stateStore)

        XCTAssertNil(viewModel.currentEntry)
        XCTAssertNil(viewModel.currentItem)
        XCTAssertFalse(viewModel.progressTick())
        XCTAssertFalse(viewModel.moveForward())
    }

    func testOnAppearHydratesSeenStateFromStore() async {
        let stateStore = StoryStateStoreMock(
            seenProfileIDs: ["profile-0"],
            lastViewedItemIndices: ["profile-0": 2]
        )
        let entries = [StoryTestFactory.entry(index: 0)]
        let viewModel = StoryViewerViewModel(entries: entries, startIndex: 0, stateStore: stateStore)

        await viewModel.onAppear()

        XCTAssertTrue(viewModel.isCurrentEntrySeen)
        XCTAssertEqual(viewModel.lastViewedItemIndices["profile-0"], 2)
    }

    func testMoveForwardMovesToNextItemInsideSameProfileAndRecordsCompletedItem() {
        let stateStore = StoryStateStoreMock()
        let entries = [StoryTestFactory.entry(index: 0, itemCount: 2)]
        let viewModel = StoryViewerViewModel(entries: entries, startIndex: 0, stateStore: stateStore)

        let shouldDismiss = viewModel.moveForward()

        XCTAssertFalse(shouldDismiss)
        XCTAssertEqual(viewModel.currentEntryIndex, 0)
        XCTAssertEqual(viewModel.currentItemIndex, 1)
        XCTAssertEqual(viewModel.currentItemProgress, 0)
        XCTAssertEqual(viewModel.lastViewedItemIndices["profile-0"], 0)
        XCTAssertFalse(viewModel.isCurrentItemResolved)
    }

    func testMoveForwardWithinProfileDoesNotMarkSeenBeforeLastItem() async {
        let stateStore = StoryStateStoreMock()
        let entries = [StoryTestFactory.entry(index: 0, itemCount: 2)]
        let viewModel = StoryViewerViewModel(entries: entries, startIndex: 0, stateStore: stateStore)

        let shouldDismiss = viewModel.moveForward()
        let isSeenInStore = await stateStore.isSeen(profileID: "profile-0")

        XCTAssertFalse(shouldDismiss)
        XCTAssertEqual(viewModel.currentEntryIndex, 0)
        XCTAssertEqual(viewModel.currentItemIndex, 1)
        XCTAssertFalse(viewModel.isCurrentEntrySeen)
        XCTAssertFalse(isSeenInStore)
    }

    func testMoveForwardMovesToNextProfileAndMarksCompletedProfileSeen() async {
        let stateStore = StoryStateStoreMock()
        let entries = [
            StoryTestFactory.entry(index: 0),
            StoryTestFactory.entry(index: 1)
        ]
        let viewModel = StoryViewerViewModel(entries: entries, startIndex: 0, stateStore: stateStore)
        await viewModel.onAppear()

        let shouldDismiss = viewModel.moveForward()

        XCTAssertFalse(shouldDismiss)
        XCTAssertEqual(viewModel.currentEntryIndex, 1)
        XCTAssertEqual(viewModel.currentItemIndex, 0)
        XCTAssertTrue(viewModel.seenProfileIDs.contains("profile-0"))
        XCTAssertFalse(viewModel.isCurrentEntrySeen)
        XCTAssertEqual(viewModel.lastViewedItemIndices["profile-0"], 0)
        XCTAssertFalse(viewModel.isCurrentItemResolved)
    }

    func testMoveForwardReturnsDismissOnLastStory() {
        let stateStore = StoryStateStoreMock()
        let entries = [StoryTestFactory.entry(index: 0)]
        let viewModel = StoryViewerViewModel(entries: entries, startIndex: 0, stateStore: stateStore)

        XCTAssertTrue(viewModel.moveForward())
    }

    func testInitClampsStartItemIndexWithinCurrentProfileBounds() {
        let stateStore = StoryStateStoreMock()
        let entries = [StoryTestFactory.entry(index: 0, itemCount: 2)]
        let viewModel = StoryViewerViewModel(
            entries: entries,
            startIndex: 0,
            startItemIndex: 99,
            stateStore: stateStore
        )

        XCTAssertEqual(viewModel.currentItemIndex, 1)
    }

    func testProgressTickDoesNotAdvanceWhenPaused() {
        let stateStore = StoryStateStoreMock()
        let entries = [StoryTestFactory.entry(index: 0, itemCount: 2)]
        let viewModel = StoryViewerViewModel(entries: entries, startIndex: 0, stateStore: stateStore)

        viewModel.setCurrentItemResolved(true)
        viewModel.setPaused(true)
        _ = viewModel.progressTick()

        XCTAssertEqual(viewModel.currentItemProgress, 0)
    }

    func testProgressTickDoesNotAdvanceWhileCurrentItemIsLoading() {
        let stateStore = StoryStateStoreMock()
        let entries = [StoryTestFactory.entry(index: 0, itemCount: 2)]
        let viewModel = StoryViewerViewModel(
            entries: entries,
            startIndex: 0,
            stateStore: stateStore,
            tickInterval: 1.0,
            itemDuration: 4.0
        )

        let shouldDismiss = viewModel.progressTick()

        XCTAssertFalse(shouldDismiss)
        XCTAssertEqual(viewModel.currentItemProgress, 0)
    }

    func testProgressTickDismissesWhenLastStoryCompletes() {
        let stateStore = StoryStateStoreMock()
        let entries = [StoryTestFactory.entry(index: 0)]
        let viewModel = StoryViewerViewModel(
            entries: entries,
            startIndex: 0,
            stateStore: stateStore,
            tickInterval: 4.0,
            itemDuration: 4.0
        )

        viewModel.setCurrentItemResolved(true)
        let shouldDismiss = viewModel.progressTick()

        XCTAssertTrue(shouldDismiss)
        XCTAssertTrue(viewModel.isCurrentEntrySeen)
    }

    func testMoveBackwardResetsCurrentItemWhenProgressPassedThreshold() {
        let stateStore = StoryStateStoreMock()
        let entries = [StoryTestFactory.entry(index: 0, itemCount: 2)]
        let viewModel = StoryViewerViewModel(
            entries: entries,
            startIndex: 0,
            stateStore: stateStore,
            tickInterval: 1.0,
            itemDuration: 4.0
        )

        viewModel.setCurrentItemResolved(true)
        _ = viewModel.moveForward()
        viewModel.setCurrentItemResolved(true)
        _ = viewModel.progressTick()
        XCTAssertGreaterThan(viewModel.currentItemProgress, 0.15)

        viewModel.moveBackward()

        XCTAssertEqual(viewModel.currentItemIndex, 1)
        XCTAssertEqual(viewModel.currentItemProgress, 0)
        XCTAssertFalse(viewModel.isCurrentItemResolved)
    }

    func testMoveBackwardMovesToPreviousProfileLastItemWithoutMarkingSeen() {
        let stateStore = StoryStateStoreMock()
        let entries = [
            StoryTestFactory.entry(index: 0, itemCount: 2),
            StoryTestFactory.entry(index: 1, itemCount: 1)
        ]
        let viewModel = StoryViewerViewModel(entries: entries, startIndex: 1, stateStore: stateStore)

        viewModel.moveBackward()

        XCTAssertEqual(viewModel.currentEntryIndex, 0)
        XCTAssertEqual(viewModel.currentItemIndex, 1)
        XCTAssertFalse(viewModel.isCurrentEntrySeen)
        XCTAssertFalse(viewModel.isCurrentItemResolved)
    }

    func testMoveForwardStartsNextProfileAtFirstUnviewedItem() {
        let stateStore = StoryStateStoreMock(lastViewedItemIndices: ["profile-1": 1])
        let entries = [
            StoryTestFactory.entry(index: 0),
            StoryTestFactory.entry(index: 1, itemCount: 4)
        ]
        let viewModel = StoryViewerViewModel(
            entries: entries,
            startIndex: 0,
            stateStore: stateStore,
            initialLastViewedItemIndices: ["profile-1": 1]
        )

        _ = viewModel.moveForward()

        XCTAssertEqual(viewModel.currentEntryIndex, 1)
        XCTAssertEqual(viewModel.currentItemIndex, 2)
        XCTAssertFalse(viewModel.isCurrentItemResolved)
    }

    func testToggleLikeForCurrentItemTogglesState() {
        let stateStore = StoryStateStoreMock()
        let entries = [StoryTestFactory.entry(index: 0)]
        let viewModel = StoryViewerViewModel(entries: entries, startIndex: 0, stateStore: stateStore)

        viewModel.toggleLikeForCurrentItem()
        XCTAssertTrue(viewModel.isCurrentItemLiked)

        viewModel.toggleLikeForCurrentItem()
        XCTAssertFalse(viewModel.isCurrentItemLiked)
    }
}
