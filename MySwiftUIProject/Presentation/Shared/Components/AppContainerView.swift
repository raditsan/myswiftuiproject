//
//  ToastContainerView.swift
//  MySwiftUIProject
//
//  Created by Feature Generator on 24/08/26.
//

import SwiftUI

public struct AppContainerView<Content: View>: View {
    @ObservedObject var alertCoordinator: AlertCoordinator
    let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.alertCoordinator = Container.shared.router().alertCoordinator
        self.content = content()
    }

    public var body: some View {
        ZStack(alignment: .top) {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            if let currentToast = alertCoordinator.currentToast {
                ToastOverlayView(toast: currentToast) {
                    alertCoordinator.dismissToast()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .zIndex(999)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: alertCoordinator.currentToast)
    }
}
