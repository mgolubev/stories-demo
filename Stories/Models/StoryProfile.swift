//
//  StoryProfile.swift
//  Stories
//
//  Created by Michael Golubev on 12.03.2026.
//

import Foundation

struct StoryProfile: Identifiable, Hashable {
    let id: String
    let username: String
    let avatarURL: URL
    let items: [StoryItem]
}
