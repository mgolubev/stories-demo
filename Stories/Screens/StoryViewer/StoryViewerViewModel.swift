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
    @Published private(set) var isPaused = false

    private let entries: [StoryListEntry]
    private let stateStore: any StoryStateStoring
    private let tickInterval: Double
    private let itemDuration: Double
    private var didApplyInitialSeenState = false

    init(
        entries: [StoryListEntry],
        startIndex: Int,
        stateStore: any StoryStateStoring,
        tickInterval: Double = 0.05,
        itemDuration: Double = 4.0
    ) {
        self.entries = entries
        self.stateStore = stateStore
        self.tickInterval = tickInterval
        self.itemDuration = itemDuration

        if entries.isEmpty {
            self.currentEntryIndex = 0
        } else {
            self.currentEntryIndex = min(max(startIndex, 0), entries.count - 1)
        }

        self.seenProfileIDs = []
        self.likedItemIDs = []
    }

    func onAppear() async {
        guard !didApplyInitialSeenState else { return }
        didApplyInitialSeenState = true
        seenProfileIDs = await stateStore.seenProfileIDs()
        likedItemIDs = await stateStore.likedItemIDs()
        await markCurrentProfileSeenPersistingImmediately()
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

        let currentItemCount = currentEntry.profile.items.count
        if currentItemIndex < currentItemCount - 1 {
            currentItemIndex += 1
            currentItemProgress = 0
            return false
        }

        let nextEntryIndex = currentEntryIndex + 1
        guard entries.indices.contains(nextEntryIndex) else {
            return true
        }

        currentEntryIndex = nextEntryIndex
        currentItemIndex = 0
        currentItemProgress = 0
        markCurrentProfileSeen()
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
        markCurrentProfileSeen()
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

    private func markCurrentProfileSeen() {
        guard let currentEntry else { return }
        let profileID = currentEntry.profile.id
        let inserted = seenProfileIDs.insert(profileID).inserted
        guard inserted else { return }
        Task {
            await stateStore.markSeen(profileID: profileID)
        }
    }

    private func markCurrentProfileSeenPersistingImmediately() async {
        guard let currentEntry else { return }
        let profileID = currentEntry.profile.id
        let inserted = seenProfileIDs.insert(profileID).inserted
        guard inserted else { return }
        await stateStore.markSeen(profileID: profileID)
    }
}
