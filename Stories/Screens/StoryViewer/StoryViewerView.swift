//
//  StoryViewerView.swift
//  Stories
//
//  Created by Michael Golubev on 12.03.2026.
//

import SwiftUI
import Combine

struct StoryViewerView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: StoryViewerViewModel
    private let timer = Timer.publish(every: 0.05, on: .main, in: .common).autoconnect()

    init(viewModel: StoryViewerViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()

            if let currentEntry = viewModel.currentEntry, let currentItem = viewModel.currentItem {
                interactionOverlay(entry: currentEntry)
                    .background {
                        StoryRemoteImageView(url: currentItem.imageURL)
                    }
            } else {
                Text("No stories")
                    .foregroundStyle(.white)
            }
        }
        .statusBarHidden()
        .onAppear {
            viewModel.onAppear()
        }
        .onReceive(timer) { _ in
            if viewModel.progressTick() {
                dismiss()
            }
        }
        .gesture(
            DragGesture(minimumDistance: 20)
                .onEnded { value in
                    if value.translation.height > 120 {
                        dismiss()
                    }
                }
        )
    }

    @ViewBuilder
    private func interactionOverlay(entry: StoryListEntry) -> some View {
        ZStack {
            StoryScrimOverlayView()

            VStack(spacing: 0) {
                StoryViewerTopBarView(
                    segmentCount: entry.profile.items.count,
                    currentSegmentIndex: viewModel.currentItemIndex,
                    currentSegmentProgress: viewModel.currentItemProgress,
                    avatarURL: entry.profile.avatarURL,
                    username: entry.profile.username,
                    postedAtLabel: viewModel.currentItem?.postedAtLabel,
                    onClose: {
                        dismiss()
                    }
                )

                HStack(spacing: 0) {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            viewModel.moveBackward()
                        }

                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if viewModel.moveForward() {
                                dismiss()
                            }
                        }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                StoryViewerBottomBarView(
                    isSeen: viewModel.isCurrentEntrySeen,
                    isLiked: viewModel.isCurrentItemLiked,
                    onLikeTap: {
                        viewModel.toggleLikeForCurrentItem()
                    }
                )
            }
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}
