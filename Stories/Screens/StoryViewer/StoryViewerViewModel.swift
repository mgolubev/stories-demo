//
//  StoryViewerViewModel.swift
//  Stories
//
//  Created by Michael Golubev on 12.03.2026.
//

import Foundation
import Combine

@MainActor
final class StoryViewerViewModel: ObservableObject {
    @Published private(set) var currentEntryIndex: Int
    @Published private(set) var currentItemIndex = 0
    @Published private(set) var currentItemProgress = 0.0
    @Published private(set) var seenProfileIDs: Set<String>
    @Published private(set) var likedItemIDs: Set<String>
    @Published private(set) var lastViewedItemIndices: [String: Int]
    @Published private(set) var isCurrentItemResolved = false
    @Published private(set) var isPaused = false

    private let entries: [StoryListEntry]
    private let stateStore: any StoryStateStoring
    private let tickInterval: Double
    private let itemDuration: Double
    private var didApplyInitialSeenState = false

    init(
        entries: [StoryListEntry],
        startIndex: Int,
        startItemIndex: Int = 0,
        stateStore: any StoryStateStoring,
        initialSeenProfileIDs: Set<String> = [],
        initialLastViewedItemIndices: [String: Int] = [:],
        tickInterval: Double = 0.05,
        itemDuration: Double = 4.0
    ) {
        self.entries = entries
        self.stateStore = stateStore
        self.tickInterval = tickInterval
        self.itemDuration = itemDuration

        let clampedEntryIndex: Int
        if entries.isEmpty {
            clampedEntryIndex = 0
        } else {
            clampedEntryIndex = min(max(startIndex, 0), entries.count - 1)
        }

        let initialItemCount = entries.indices.contains(clampedEntryIndex)
            ? entries[clampedEntryIndex].profile.items.count
            : 0
        let clampedItemIndex: Int
        if initialItemCount == 0 {
            clampedItemIndex = 0
        } else {
            clampedItemIndex = min(max(startItemIndex, 0), initialItemCount - 1)
        }

        self.currentEntryIndex = clampedEntryIndex
        self.currentItemIndex = clampedItemIndex
        self.seenProfileIDs = initialSeenProfileIDs
        self.likedItemIDs = []
        self.lastViewedItemIndices = initialLastViewedItemIndices
    }

    func onAppear() async {
        guard !didApplyInitialSeenState else { return }
        didApplyInitialSeenState = true
        seenProfileIDs = await stateStore.seenProfileIDs()
        likedItemIDs = await stateStore.likedItemIDs()
        lastViewedItemIndices = await stateStore.lastViewedItemIndices()
    }

    var currentEntry: StoryListEntry? {
        guard entries.indices.contains(currentEntryIndex) else { return nil }
        return entries[currentEntryIndex]
    }

    var currentItem: StoryItem? {
        guard let currentEntry else { return nil }
        guard currentEntry.profile.items.indices.contains(currentItemIndex) else { return nil }
        return currentEntry.profile.items[currentItemIndex]
    }

    var isCurrentItemLiked: Bool {
        guard let currentItem else { return false }
        return likedItemIDs.contains(currentItem.id)
    }

    var isCurrentEntrySeen: Bool {
        guard let currentEntry else { return false }
        return seenProfileIDs.contains(currentEntry.profile.id)
    }

    @discardableResult
    func progressTick() -> Bool {
        guard !isPaused else { return false }
        guard isCurrentItemResolved else { return false }
        guard currentEntry != nil else { return false }
        currentItemProgress += tickInterval / itemDuration
        if currentItemProgress >= 1 {
            return moveForward()
        }
        return false
    }

    @discardableResult
    func moveForward() -> Bool {
        guard let currentEntry else { return false }
        let currentProfileID = currentEntry.profile.id
        let completedItemIndex = currentItemIndex

        let currentItemCount = currentEntry.profile.items.count
        if currentItemIndex < currentItemCount - 1 {
            recordViewedItem(index: completedItemIndex, profileID: currentProfileID)
            currentItemIndex += 1
            currentItemProgress = 0
            isCurrentItemResolved = false
            return false
        }

        recordViewedItem(index: completedItemIndex, profileID: currentProfileID)
        markSeen(profileID: currentProfileID)

        let nextEntryIndex = currentEntryIndex + 1
        guard entries.indices.contains(nextEntryIndex) else {
            return true
        }

        currentEntryIndex = nextEntryIndex
        currentItemIndex = startItemIndex(for: entries[nextEntryIndex])
        currentItemProgress = 0
        isCurrentItemResolved = false
        return false
    }

    func moveBackward() {
        if currentItemProgress > 0.15 {
            currentItemProgress = 0
            return
        }

        if currentItemIndex > 0 {
            currentItemIndex -= 1
            currentItemProgress = 0
            isCurrentItemResolved = false
            return
        }

        let previousEntryIndex = currentEntryIndex - 1
        guard entries.indices.contains(previousEntryIndex) else {
            currentItemProgress = 0
            return
        }

        currentEntryIndex = previousEntryIndex
        currentItemIndex = max(0, entries[previousEntryIndex].profile.items.count - 1)
        currentItemProgress = 0
        isCurrentItemResolved = false
    }

    func toggleLikeForCurrentItem() {
        guard let currentItem else { return }
        let isLiked = likedItemIDs.contains(currentItem.id)
        if isLiked {
            likedItemIDs.remove(currentItem.id)
        } else {
            likedItemIDs.insert(currentItem.id)
        }
        Task {
            await stateStore.toggleLike(itemID: currentItem.id)
        }
    }

    func setPaused(_ value: Bool) {
        isPaused = value
    }

    func setCurrentItemResolved(_ value: Bool) {
        isCurrentItemResolved = value
    }

    private func recordViewedItem(index: Int, profileID: String) {
        guard index >= 0 else { return }

        let currentIndex = lastViewedItemIndices[profileID] ?? -1
        guard index > currentIndex else { return }

        lastViewedItemIndices[profileID] = index
        Task {
            await stateStore.setLastViewedItemIndex(index, profileID: profileID)
        }
    }

    private func markSeen(profileID: String) {
        let inserted = seenProfileIDs.insert(profileID).inserted
        guard inserted else { return }
        Task {
            await stateStore.markSeen(profileID: profileID)
        }
    }

    private func startItemIndex(for entry: StoryListEntry) -> Int {
        let profileID = entry.profile.id
        let itemCount = entry.profile.items.count

        guard itemCount > 0 else { return 0 }
        guard !seenProfileIDs.contains(profileID) else { return 0 }

        let lastViewedItemIndex = lastViewedItemIndices[profileID] ?? -1
        return min(max(lastViewedItemIndex + 1, 0), itemCount - 1)
    }
}
