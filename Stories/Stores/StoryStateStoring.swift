//
//  StoryStateStoring.swift
//  Stories
//
//  Created by Michael Golubev on 12.03.2026.
//

import Foundation

protocol StoryStateStoring: Sendable {
    func seenProfileIDs() async -> Set<String>
    func likedItemIDs() async -> Set<String>

    func isSeen(profileID: String) async -> Bool
    func markSeen(profileID: String) async

    func isLiked(itemID: String) async -> Bool
    func toggleLike(itemID: String) async
}
