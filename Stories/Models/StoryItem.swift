//
//  StoryItem.swift
//  Stories
//
//  Created by Michael Golubev on 12.03.2026.
//

import Foundation

struct StoryItem: Identifiable, Hashable {
    let id: String
    let imageURL: URL
    let postedAtLabel: String
}
