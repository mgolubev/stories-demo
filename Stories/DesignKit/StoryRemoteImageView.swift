//
//  StoryRemoteImageView.swift
//  Stories
//
//  Created by Michael Golubev on 12.03.2026.
//

import SwiftUI

struct StoryRemoteImageView: View {
    let url: URL

    var body: some View {
        ZStack {
            Color.black

            AsyncImage(url: url, transaction: Transaction(animation: .none)) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    Color.gray.opacity(0.3)
                        .overlay {
                            Image(systemName: "photo")
                                .font(.largeTitle)
                                .foregroundStyle(.white.opacity(0.8))
                        }
                case .empty:
                    Color.black
                        .overlay {
                            ProgressView()
                                .tint(.white)
                        }
                @unknown default:
                    Color.black
                }
            }
        }
        .clipped()
        .ignoresSafeArea()
        .id(url.absoluteString)
    }
}
