//
//  StoryProgressSegmentsView.swift
//  Stories
//
//  Created by Michael Golubev on 12.03.2026.
//

import SwiftUI

struct StoryProgressSegmentsView: View {
    let segmentCount: Int
    let currentSegmentIndex: Int
    let currentSegmentProgress: Double

    var body: some View {
        HStack(spacing: 4) {
            ForEach(Array(0..<max(segmentCount, 0)), id: \.self) { index in
                GeometryReader { proxy in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(.white.opacity(0.35))
                        Capsule()
                            .fill(.white)
                            .frame(width: proxy.size.width * segmentProgress(for: index))
                    }
                }
                .frame(height: 3)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func segmentProgress(for index: Int) -> Double {
        if index < currentSegmentIndex { return 1 }
        if index > currentSegmentIndex { return 0 }
        return min(max(currentSegmentProgress, 0), 1)
    }
}
