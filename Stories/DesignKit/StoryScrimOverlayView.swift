//
//  StoryScrimOverlayView.swift
//  Stories
//
//  Created by Michael Golubev on 12.03.2026.
//

import SwiftUI

struct StoryScrimOverlayView: View {
    var body: some View {
        VStack(spacing: 0) {
            LinearGradient(
                colors: [.black.opacity(0.55), .black.opacity(0.12), .clear],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 170)

            Spacer(minLength: 0)

            LinearGradient(
                colors: [.clear, .black.opacity(0.2), .black.opacity(0.5)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 190)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}
