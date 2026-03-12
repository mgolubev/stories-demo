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

    func testOnAppearMarksCurrentProfileSeen() async {
        let stateStore = StoryStateStoreMock()
        let entries = [StoryTestFactory.entry(index: 0)]
        let viewModel = StoryViewerViewModel(entries: entries, startIndex: 0, stateStore: stateStore)

        await viewModel.onAppear()
        let isSeenInStore = await stateStore.isSeen(profileID: "profile-0")

        XCTAssertTrue(viewModel.isCurrentEntrySeen)
        XCTAssertTrue(isSeenInStore)
    }

    func testMoveForwardMovesToNextItemInsideSameProfile() {
        let stateStore = StoryStateStoreMock()
        let entries = [StoryTestFactory.entry(index: 0, itemCount: 2)]
        let viewModel = StoryViewerViewModel(entries: entries, startIndex: 0, stateStore: stateStore)

        let shouldDismiss = viewModel.moveForward()

        XCTAssertFalse(shouldDismiss)
        XCTAssertEqual(viewModel.currentEntryIndex, 0)
        XCTAssertEqual(viewModel.currentItemIndex, 1)
        XCTAssertEqual(viewModel.currentItemProgress, 0)
    }

    func testMoveForwardMovesToNextProfileAndMarksSeen() async {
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
        XCTAssertTrue(viewModel.isCurrentEntrySeen)
    }

    func testMoveForwardReturnsDismissOnLastStory() {
        let stateStore = StoryStateStoreMock()
        let entries = [StoryTestFactory.entry(index: 0)]
        let viewModel = StoryViewerViewModel(entries: entries, startIndex: 0, stateStore: stateStore)

        XCTAssertTrue(viewModel.moveForward())
    }

    func testProgressTickDoesNotAdvanceWhenPaused() {
        let stateStore = StoryStateStoreMock()
        let entries = [StoryTestFactory.entry(index: 0, itemCount: 2)]
        let viewModel = StoryViewerViewModel(entries: entries, startIndex: 0, stateStore: stateStore)

        viewModel.setPaused(true)
        _ = viewModel.progressTick()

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

        let shouldDismiss = viewModel.progressTick()

        XCTAssertTrue(shouldDismiss)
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

        _ = viewModel.moveForward()
        _ = viewModel.progressTick()
        XCTAssertGreaterThan(viewModel.currentItemProgress, 0.15)

        viewModel.moveBackward()

        XCTAssertEqual(viewModel.currentItemIndex, 1)
        XCTAssertEqual(viewModel.currentItemProgress, 0)
    }

    func testMoveBackwardMovesToPreviousProfileLastItemAndMarksSeen() {
        let stateStore = StoryStateStoreMock()
        let entries = [
            StoryTestFactory.entry(index: 0, itemCount: 2),
            StoryTestFactory.entry(index: 1, itemCount: 1)
        ]
        let viewModel = StoryViewerViewModel(entries: entries, startIndex: 1, stateStore: stateStore)

        viewModel.moveBackward()

        XCTAssertEqual(viewModel.currentEntryIndex, 0)
        XCTAssertEqual(viewModel.currentItemIndex, 1)
        XCTAssertTrue(viewModel.isCurrentEntrySeen)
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
