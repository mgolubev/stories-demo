//
//  StoryStateStoring.swift
//  Stories
//
//  Created by Michael Golubev on 12.03.2026.
//

import Foundation

@MainActor
protocol StoryStateStoring: AnyObject {
    var seenProfileIDs: Set<String> { get }
    var likedItemIDs: Set<String> { get }

    func isSeen(profileID: String) -> Bool
    func markSeen(profileID: String)

    func isLiked(itemID: String) -> Bool
    func toggleLike(itemID: String)
}
