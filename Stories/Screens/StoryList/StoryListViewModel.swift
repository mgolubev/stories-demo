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
        self.seenProfileIDs = []
    }

    func loadInitialIfNeeded() async {
        guard !didLoadInitial else { return }
        didLoadInitial = true
        await refreshSeenState()
        await loadNextPage()
    }

    func isSeen(profileID: String) -> Bool {
        seenProfileIDs.contains(profileID)
    }

    func markSeen(profileID: String) async {
        _ = seenProfileIDs.insert(profileID)
        await stateStore.markSeen(profileID: profileID)
    }

    func refreshSeenState() async {
        seenProfileIDs = await stateStore.seenProfileIDs()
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

struct StoryViewerPresentationState: Identifiable {
    let id = UUID()
    let entries: [StoryListEntry]
    let startIndex: Int
    let startItemIndex: Int
    let stateStore: any StoryStateStoring
    let initialSeenProfileIDs: Set<String>
    let initialLastViewedItemIndices: [String: Int]
}

extension StoryListViewModel {
    func makeStoryViewerPresentation(entries: [StoryListEntry], startIndex: Int) async -> StoryViewerPresentationState {
        let initialSeenProfileIDs = seenProfileIDs
        let initialLastViewedItemIndices = await stateStore.lastViewedItemIndices()
        let startItemIndex = Self.startItemIndex(
            entries: entries,
            startIndex: startIndex,
            seenProfileIDs: initialSeenProfileIDs,
            lastViewedItemIndices: initialLastViewedItemIndices
        )

        return StoryViewerPresentationState(
            entries: entries,
            startIndex: startIndex,
            startItemIndex: startItemIndex,
            stateStore: stateStore,
            initialSeenProfileIDs: initialSeenProfileIDs,
            initialLastViewedItemIndices: initialLastViewedItemIndices
        )
    }

    func makeStoryViewerViewModel(from presentation: StoryViewerPresentationState) -> StoryViewerViewModel {
        StoryViewerViewModel(
            entries: presentation.entries,
            startIndex: presentation.startIndex,
            startItemIndex: presentation.startItemIndex,
            stateStore: presentation.stateStore,
            initialSeenProfileIDs: presentation.initialSeenProfileIDs,
            initialLastViewedItemIndices: presentation.initialLastViewedItemIndices
        )
    }

    private static func startItemIndex(
        entries: [StoryListEntry],
        startIndex: Int,
        seenProfileIDs: Set<String>,
        lastViewedItemIndices: [String: Int]
    ) -> Int {
        guard entries.indices.contains(startIndex) else { return 0 }

        let entry = entries[startIndex]
        let profileID = entry.profile.id
        let itemCount = entry.profile.items.count

        guard itemCount > 0 else { return 0 }
        guard !seenProfileIDs.contains(profileID) else { return 0 }

        let lastViewedItemIndex = lastViewedItemIndices[profileID] ?? -1
        return min(max(lastViewedItemIndex + 1, 0), itemCount - 1)
    }
}
