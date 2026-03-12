//
//  StoryListViewModel.swift
//  Stories
//
//  Created by Michael Golubev on 12.03.2026.
//

import Foundation
import Combine

@MainActor
final class StoryListViewModel: ObservableObject {
    @Published private(set) var entries: [StoryListEntry] = []
    @Published private(set) var isLoadingPage = false
    @Published private(set) var seenProfileIDs: Set<String>

    private let repository: StoryRepository
    private let stateStore: any StoryStateStoring
    private let pageSize: Int
    private let prefetchThreshold: Int

    private var nextPage = 0
    private var didLoadInitial = false

    // Workaround for a Swift Concurrency runtime crash observed in unit tests
    // during deallocation of @MainActor view models.
    nonisolated deinit {}

    init(
        repository: StoryRepository,
        stateStore: any StoryStateStoring,
        pageSize: Int = 18,
        prefetchThreshold: Int = 5
    ) {
        self.repository = repository
        self.stateStore = stateStore
        self.pageSize = pageSize
        self.prefetchThreshold = prefetchThreshold
        self.seenProfileIDs = stateStore.seenProfileIDs
    }

    func loadInitialIfNeeded() async {
        guard !didLoadInitial else { return }
        didLoadInitial = true
        await loadNextPage()
    }

    func isSeen(profileID: String) -> Bool {
        seenProfileIDs.contains(profileID)
    }

    func markSeen(profileID: String) {
        stateStore.markSeen(profileID: profileID)
        seenProfileIDs = stateStore.seenProfileIDs
    }

    func refreshSeenState() {
        seenProfileIDs = stateStore.seenProfileIDs
    }

    func loadNextPageIfNeeded(currentEntryID: String) async {
        guard let index = entries.firstIndex(where: { $0.id == currentEntryID }) else { return }
        guard index >= entries.count - prefetchThreshold else { return }
        await loadNextPage()
    }

    private func loadNextPage() async {
        guard !isLoadingPage else { return }
        isLoadingPage = true

        let page = nextPage
        nextPage += 1

        let newEntries = await repository.fetchPage(page: page, pageSize: pageSize)
        entries.append(contentsOf: newEntries)

        isLoadingPage = false
    }
}

extension StoryListViewModel {
    func makeStoryViewerViewModel(entries: [StoryListEntry], startIndex: Int) -> StoryViewerViewModel {
        StoryViewerViewModel(
            entries: entries,
            startIndex: startIndex,
            stateStore: stateStore
        )
    }
}
