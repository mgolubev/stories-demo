//
//  StoryRepository.swift
//  Stories
//
//  Created by Michael Golubev on 12.03.2026.
//

import Foundation

protocol StoryRepository {
    func fetchPage(page: Int, pageSize: Int) async -> [StoryListEntry]
}

struct DemoStoryRepository: StoryRepository {
    private let baseProfiles = StorySeedFactory.makeProfiles()

    func fetchPage(page: Int, pageSize: Int) async -> [StoryListEntry] {
        try? await Task.sleep(for: .milliseconds(180))

        let startIndex = page * pageSize
        return (0..<pageSize).map { offset in
            let absoluteIndex = startIndex + offset
            let profile = baseProfiles[absoluteIndex % baseProfiles.count]
            return StoryListEntry(id: "entry-\(absoluteIndex)", profile: profile)
        }
    }
}

enum StorySeedFactory {
    static func makeProfiles() -> [StoryProfile] {
        let usernames = [
            "alexa", "marco", "lina", "daniel", "victoria", "matt",
            "sarah", "romeo", "mia", "niko", "eva", "arthur"
        ]

        return usernames.enumerated().map { index, username in
            let profileID = "profile-\(index)"
            let avatarURL = URL(string: "https://picsum.photos/seed/\(profileID)-avatar/160/160")!

            let items = (0..<3).map { storyIndex in
                StoryItem(
                    id: "\(profileID)-story-\(storyIndex)",
                    imageURL: URL(
                        string: "https://picsum.photos/seed/\(profileID)-story-\(storyIndex)/1080/1920"
                    )!,
                    postedAtLabel: "\(2 + (storyIndex * 3))h"
                )
            }

            return StoryProfile(
                id: profileID,
                username: username,
                avatarURL: avatarURL,
                items: items
            )
        }
    }
}
