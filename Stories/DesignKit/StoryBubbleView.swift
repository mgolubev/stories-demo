//
//  StoryBubbleView.swift
//  Stories
//
//  Created by Michael Golubev on 12.03.2026.
//

import SwiftUI

struct StoryBubbleView: View {
    let username: String
    let avatarURL: URL
    let isSeen: Bool

    private var ringStyle: AnyShapeStyle {
        if isSeen {
            AnyShapeStyle(Color.gray.opacity(0.55))
        } else {
            AnyShapeStyle(
                LinearGradient(
                    colors: [.pink, .orange, .yellow],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
    }

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .strokeBorder(lineWidth: 3)
                    .foregroundStyle(ringStyle)
                    .frame(width: 78, height: 78)

                RemoteAvatarView(url: avatarURL, size: 68)
            }

            Text(username)
                .font(.caption)
                .lineLimit(1)
        }
        .frame(width: 86)
    }
}
