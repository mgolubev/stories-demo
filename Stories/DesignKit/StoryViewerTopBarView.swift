//
//  StoryViewerTopBarView.swift
//  Stories
//
//  Created by Michael Golubev on 12.03.2026.
//

import SwiftUI

struct StoryViewerTopBarView: View {
    let segmentCount: Int
    let currentSegmentIndex: Int
    let currentSegmentProgress: Double
    let avatarURL: URL
    let username: String
    let postedAtLabel: String?
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            StoryProgressSegmentsView(
                segmentCount: segmentCount,
                currentSegmentIndex: currentSegmentIndex,
                currentSegmentProgress: currentSegmentProgress
            )

            HStack(spacing: 10) {
                RemoteAvatarView(url: avatarURL, size: 32)

                Text(username)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)

                if let postedAtLabel {
                    Text(postedAtLabel)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.7))
                }

                Spacer()

                CircularIconButton(
                    systemImageName: "xmark",
                    imageFont: .subheadline.weight(.bold),
                    imagePadding: 8,
                    backgroundOpacity: 0.4,
                    action: onClose
                )
            }
            .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
