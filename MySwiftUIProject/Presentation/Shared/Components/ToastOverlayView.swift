//
//  ToastOverlayView.swift
//  MySwiftUIProject
//
//  Created by raditsan on 24/08/26.
//

import SwiftUI

public struct ToastOverlayView: View {
    let toast: ToastMessage
    let onDismiss: () -> Void

    public init(toast: ToastMessage, onDismiss: @escaping () -> Void) {
        self.toast = toast
        self.onDismiss = onDismiss
    }

    public var body: some View {
        HStack(spacing: 14) {
            Image(systemName: toast.style.iconName)
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(toast.style.color)

            VStack(alignment: .leading, spacing: 2) {
                Text(toast.title)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)

                if let message = toast.message {
                    Text(message)
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.secondary)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.leading, 16)
        .padding(.trailing, 4)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(UIColor.secondarySystemGroupedBackground))
                .shadow(color: Color.black.opacity(0.12), radius: 12, x: 0, y: 6)
        )
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .gesture(
            DragGesture(minimumDistance: 10)
                .onEnded { value in
                    if value.translation.height < -10 {
                        onDismiss()
                    }
                }
        )
    }
}
