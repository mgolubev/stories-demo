//
//  CachedRemoteImageView.swift
//  Stories
//
//  Created by Michael Golubev on 19.03.2026.
//

import SwiftUI
import UIKit

private enum CachedRemoteImagePhase {
    case empty
    case success(Image)
    case failure
}

struct CachedRemoteImageView<Content: View, Placeholder: View, Failure: View>: View {
    let url: URL
    let transaction: Transaction

    @State private var phase: CachedRemoteImagePhase = .empty

    private let content: (Image) -> Content
    private let placeholder: () -> Placeholder
    private let failure: () -> Failure
    private let onResolvedStateChange: ((Bool) -> Void)?

    init(
        url: URL,
        transaction: Transaction = Transaction(animation: .default),
        onResolvedStateChange: ((Bool) -> Void)? = nil,
        @ViewBuilder content: @escaping (Image) -> Content,
        @ViewBuilder placeholder: @escaping () -> Placeholder,
        @ViewBuilder failure: @escaping () -> Failure
    ) {
        self.url = url
        self.transaction = transaction
        self.onResolvedStateChange = onResolvedStateChange
        self.content = content
        self.placeholder = placeholder
        self.failure = failure
    }

    var body: some View {
        Group {
            switch phase {
            case .success(let image):
                content(image)
            case .failure:
                failure()
            case .empty:
                placeholder()
            }
        }
        .task(id: url) {
            await loadImage()
        }
    }

    private func updatePhase(_ newPhase: CachedRemoteImagePhase) async {
        await MainActor.run {
            withTransaction(transaction) {
                phase = newPhase
            }

            switch newPhase {
            case .empty:
                onResolvedStateChange?(false)
            case .success, .failure:
                onResolvedStateChange?(true)
            }
        }
    }

    private func loadImage() async {
        await updatePhase(.empty)

        do {
            let data = try await RemoteImagePipeline.shared.data(for: url)
            guard let image = UIImage(data: data) else {
                await updatePhase(.failure)
                return
            }

            await updatePhase(.success(Image(uiImage: image)))
        } catch {
            await updatePhase(.failure)
        }
    }
}
