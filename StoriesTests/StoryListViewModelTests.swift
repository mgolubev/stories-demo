import XCTest
@testable import Stories

@MainActor
final class StoryListViewModelTests: XCTestCase {
    func testLoadInitialIfNeededLoadsOnlyOnce() async {
        let repository = StoryRepositorySpy { page, pageSize in
            (0..<pageSize).map { StoryTestFactory.entry(index: page * pageSize + $0) }
        }
        let stateStore = StoryStateStoreMock()
        let viewModel = StoryListViewModel(repository: repository, stateStore: stateStore)

        await viewModel.loadInitialIfNeeded()
        await viewModel.loadInitialIfNeeded()

        XCTAssertEqual(repository.calls.count, 1)
        XCTAssertEqual(repository.calls.map(\.page), [0])
        XCTAssertEqual(repository.calls.map(\.pageSize), [18])
        XCTAssertEqual(viewModel.entries.count, 18)
    }

    func testLoadNextPageIfNeededLoadsWhenThresholdReached() async {
        let repository = StoryRepositorySpy { page, pageSize in
            (0..<pageSize).map { StoryTestFactory.entry(index: page * pageSize + $0) }
        }
        let stateStore = StoryStateStoreMock()
        let viewModel = StoryListViewModel(
            repository: repository,
            stateStore: stateStore,
            pageSize: 2,
            prefetchThreshold: 1
        )

        await viewModel.loadInitialIfNeeded()
        await viewModel.loadNextPageIfNeeded(currentEntryID: viewModel.entries[0].id)
        await viewModel.loadNextPageIfNeeded(currentEntryID: viewModel.entries[1].id)

        XCTAssertEqual(repository.calls.count, 2)
        XCTAssertEqual(repository.calls.map(\.page), [0, 1])
        XCTAssertEqual(repository.calls.map(\.pageSize), [2, 2])
        XCTAssertEqual(viewModel.entries.count, 4)
    }

    func testLoadNextPageIfNeededDoesNotLoadBeforeThreshold() async {
        let repository = StoryRepositorySpy { page, pageSize in
            (0..<pageSize).map { StoryTestFactory.entry(index: page * pageSize + $0) }
        }
        let stateStore = StoryStateStoreMock()
        let viewModel = StoryListViewModel(
            repository: repository,
            stateStore: stateStore,
            pageSize: 4,
            prefetchThreshold: 2
        )

        await viewModel.loadInitialIfNeeded()
        await viewModel.loadNextPageIfNeeded(currentEntryID: viewModel.entries[0].id)

        XCTAssertEqual(repository.calls.count, 1)
        XCTAssertEqual(repository.calls.map(\.page), [0])
        XCTAssertEqual(repository.calls.map(\.pageSize), [4])
        XCTAssertEqual(viewModel.entries.count, 4)
    }

    func testMarkSeenUpdatesViewModelAndStoreState() async {
        let repository = StoryRepositorySpy { _, _ in [] }
        let stateStore = StoryStateStoreMock()
        let viewModel = StoryListViewModel(repository: repository, stateStore: stateStore)

        await viewModel.markSeen(profileID: "profile-42")
        let isSeenInStore = await stateStore.isSeen(profileID: "profile-42")

        XCTAssertTrue(viewModel.isSeen(profileID: "profile-42"))
        XCTAssertTrue(isSeenInStore)
    }

    func testRefreshSeenStateReadsLatestStateFromStore() async {
        let repository = StoryRepositorySpy { _, _ in [] }
        let stateStore = StoryStateStoreMock()
        let viewModel = StoryListViewModel(repository: repository, stateStore: stateStore)

        await stateStore.markSeen(profileID: "profile-7")
        await viewModel.refreshSeenState()

        XCTAssertTrue(viewModel.isSeen(profileID: "profile-7"))
    }

    func testMakeStoryViewerPresentationUsesSameStateStore() async {
        let repository = StoryRepositorySpy { _, _ in [] }
        let stateStore = StoryStateStoreMock()
        let viewModel = StoryListViewModel(repository: repository, stateStore: stateStore)
        let entries = [StoryTestFactory.entry(index: 5)]

        await viewModel.markSeen(profileID: "profile-5")
        let presentation = await viewModel.makeStoryViewerPresentation(entries: entries, startIndex: 0)
        let viewerViewModel = viewModel.makeStoryViewerViewModel(from: presentation)
        await viewerViewModel.onAppear()

        XCTAssertTrue(viewerViewModel.isCurrentEntrySeen)
    }

    func testMakeStoryViewerPresentationStartsAtFirstUnviewedItem() async {
        let repository = StoryRepositorySpy { _, _ in [] }
        let stateStore = StoryStateStoreMock(lastViewedItemIndices: ["profile-3": 1])
        let viewModel = StoryListViewModel(repository: repository, stateStore: stateStore)
        let entries = [StoryTestFactory.entry(index: 3, itemCount: 4)]

        let presentation = await viewModel.makeStoryViewerPresentation(entries: entries, startIndex: 0)

        XCTAssertEqual(presentation.startItemIndex, 2)
    }
}
