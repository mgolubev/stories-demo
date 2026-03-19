//
//  StoryListView.swift
//  Stories
//
//  Created by Michael Golubev on 12.03.2026.
//

import SwiftUI

struct StoryListView: View {
    @StateObject private var viewModel: StoryListViewModel

    @State private var viewerViewModel: StoryViewerViewModel?

    init(repository: StoryRepository, stateStore: any StoryStateStoring) {
        _viewModel = StateObject(
            wrappedValue: StoryListViewModel(
                repository: repository,
                stateStore: stateStore
            )
        )
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 0) {
                Text("Stories")
                    .font(.title2.weight(.semibold))
                    .padding(.horizontal, 16)

                storiesStrip

                Spacer(minLength: 0)
            }
            .padding(.top, 16)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(backgroundGradient.ignoresSafeArea())
        }
        .task {
            await viewModel.loadInitialIfNeeded()
        }
        .fullScreenCover(
            isPresented: Binding(
                get: { viewerViewModel != nil },
                set: { isPresented in
                    if !isPresented {
                        viewerViewModel = nil
                        Task {
                            await viewModel.refreshSeenState()
                        }
                    }
                }
            )
        ) {
            if let viewerViewModel {
                StoryViewerView(viewModel: viewerViewModel)
            }
        }
    }

    @ViewBuilder
    private var storiesStrip: some View {
        if viewModel.entries.isEmpty {
            HStack {
                Spacer()
                ProgressView("Loading stories...")
                Spacer()
            }
            .frame(height: 120)
            .padding(.horizontal, 16)
        } else {
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 14) {
                    ForEach(Array(viewModel.entries.enumerated()), id: \.element.id) { index, entry in
                        StoryBubbleView(
                            username: entry.profile.username,
                            avatarURL: entry.profile.avatarURL,
                            isSeen: viewModel.isSeen(profileID: entry.profile.id)
                        )
                        .onTapGesture {
                            Task {
                                let storyViewerViewModel = await viewModel.makeStoryViewerViewModel(
                                    entries: viewModel.entries,
                                    startIndex: index
                                )
                                viewerViewModel = storyViewerViewModel
                            }
                        }
                        .onAppear {
                            Task {
                                await viewModel.loadNextPageIfNeeded(currentEntryID: entry.id)
                            }
                        }
                    }

                    if viewModel.isLoadingPage {
                        ProgressView()
                            .padding(.horizontal, 8)
                    }
                }
                .padding(.vertical, 4)
            }
            .contentMargins(.horizontal, 16, for: .scrollContent)
            .frame(height: 130)
        }
    }

    private var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(uiColor: .systemBackground),
                Color(uiColor: .secondarySystemBackground)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}
