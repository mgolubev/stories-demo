//
//  CircularIconButton.swift
//  Stories
//
//  Created by Michael Golubev on 12.03.2026.
//

import SwiftUI

struct CircularIconButton: View {
    let systemImageName: String
    let foregroundColor: Color
    let imageFont: Font
    let imagePadding: CGFloat
    let backgroundOpacity: Double
    let action: () -> Void

    init(
        systemImageName: String,
        foregroundColor: Color = .white,
        imageFont: Font = .title2,
        imagePadding: CGFloat = 12,
        backgroundOpacity: Double = 0.35,
        action: @escaping () -> Void
    ) {
        self.systemImageName = systemImageName
        self.foregroundColor = foregroundColor
        self.imageFont = imageFont
        self.imagePadding = imagePadding
        self.backgroundOpacity = backgroundOpacity
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImageName)
                .font(imageFont)
                .foregroundStyle(foregroundColor)
                .padding(imagePadding)
                .background(.black.opacity(backgroundOpacity), in: Circle())
        }
        .buttonStyle(.plain)
    }
}
