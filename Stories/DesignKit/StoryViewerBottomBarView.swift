//
//  StoryViewerBottomBarView.swift
//  Stories
//
//  Created by Michael Golubev on 12.03.2026.
//

import SwiftUI

struct StoryViewerBottomBarView: View {
    let isSeen: Bool
    let isLiked: Bool
    let onLikeTap: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Swipe down to close")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.9))

                Text(isSeen ? "Seen" : "Unseen")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
            }

            Spacer()

            CircularIconButton(
                systemImageName: isLiked ? "heart.fill" : "heart",
                foregroundColor: isLiked ? .pink : .white,
                imageFont: .title2,
                imagePadding: 12,
                backgroundOpacity: 0.35,
                action: onLikeTap
            )
        }
    }
}
