//
//  StoryRemoteImageView.swift
//  Stories
//
//  Created by Michael Golubev on 12.03.2026.
//

import SwiftUI

struct StoryRemoteImageView: View {
    let url: URL
    let onResolvedStateChange: ((Bool) -> Void)?

    init(
        url: URL,
        onResolvedStateChange: ((Bool) -> Void)? = nil
    ) {
        self.url = url
        self.onResolvedStateChange = onResolvedStateChange
    }

    var body: some View {
        ZStack {
            Color.black

            CachedRemoteImageView(
                url: url,
                transaction: Transaction(animation: .none),
                onResolvedStateChange: onResolvedStateChange
            ) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                Color.black
                    .overlay {
                        ProgressView()
                            .tint(.white)
                    }
            } failure: {
                Color.gray.opacity(0.3)
                    .overlay {
                        Image(systemName: "photo")
                            .font(.largeTitle)
                            .foregroundStyle(.white.opacity(0.8))
                    }
            }
        }
        .clipped()
        .ignoresSafeArea()
        .id(url.absoluteString)
    }
}
