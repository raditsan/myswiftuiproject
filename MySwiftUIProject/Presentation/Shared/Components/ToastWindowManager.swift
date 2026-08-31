//
//  ToastWindowManager.swift
//  MySwiftUIProject
//
//  Created by raditsan on 28/08/26.
//

import SwiftUI
import UIKit

// MARK: - PassthroughWindow

/// Custom UIWindow that captures touches within the toast banner area and allows
/// touches below the toast to pass freely to the underlying view hierarchy (e.g. sheets, buttons).
public final class PassthroughWindow: UIWindow {
    public override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard let hitView = super.hitTest(point, with: event) else { return nil }

        // 1. If no toast is active, pass touch directly through
        guard let alertCoordinator = ToastWindowManager.shared.alertCoordinator,
              alertCoordinator.currentToast != nil else {
            return nil
        }

        // 2. Vertical threshold covering the toast area at the top of the screen
        let safeAreaTop = safeAreaInsets.top
        let toastMaxY = safeAreaTop + 140

        // If touch is below the toast region, pass it to the underlying screen (sheet, buttons, etc.)
        guard point.y >= 0 && point.y <= toastMaxY else {
            return nil
        }

        return hitView
    }
}

// MARK: - ToastWindowManager

/// Manages a global overlay UIWindow for displaying toasts above all modal sheets,
/// full-screen covers, and navigation stacks without blocking background touches.
@MainActor
public final class ToastWindowManager {
    public static let shared = ToastWindowManager()

    private(set) var alertCoordinator: AlertCoordinator?
    private var toastWindow: PassthroughWindow?

    private init() {}

    /// Configures and attaches the toast overlay window to the active UIWindowScene.
    public func configure(alertCoordinator: AlertCoordinator) {
        self.alertCoordinator = alertCoordinator

        if toastWindow != nil { return }

        if let windowScene = findActiveWindowScene() {
            setupWindow(in: windowScene, alertCoordinator: alertCoordinator)
        } else {
            // When called early in App.init(), window scene connects shortly after
            Task { @MainActor [weak self] in
                for await _ in NotificationCenter.default.notifications(named: UIScene.willConnectNotification) {
                    guard let self = self, self.toastWindow == nil else { break }
                    if let scene = self.findActiveWindowScene() {
                        self.setupWindow(in: scene, alertCoordinator: alertCoordinator)
                        break
                    }
                }
            }

            Task { @MainActor [weak self] in
                try? await Task.sleep(nanoseconds: 100_000_000)
                guard let self = self, self.toastWindow == nil else { return }
                if let scene = self.findActiveWindowScene() {
                    self.setupWindow(in: scene, alertCoordinator: alertCoordinator)
                }
            }
        }
    }

    private func findActiveWindowScene() -> UIWindowScene? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }
            ?? UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .first
    }

    private func setupWindow(in windowScene: UIWindowScene, alertCoordinator: AlertCoordinator) {
        let window = PassthroughWindow(windowScene: windowScene)
        window.windowLevel = .statusBar
        window.backgroundColor = .clear

        let hostingVC = UIHostingController(
            rootView: ToastRootOverlayView(alertCoordinator: alertCoordinator)
        )
        hostingVC.view.backgroundColor = .clear

        window.rootViewController = hostingVC
        window.isHidden = false
        self.toastWindow = window
    }
}

// MARK: - ToastRootOverlayView

/// Root SwiftUI overlay view rendered inside the global toast UIWindow.
private struct ToastRootOverlayView: View {
    @ObservedObject var alertCoordinator: AlertCoordinator
    @ObservedObject var themeManager = ThemeManager.shared

    var body: some View {
        VStack(spacing: 0) {
            if let toast = alertCoordinator.currentToast {
                ToastOverlayView(toast: toast) {
                    alertCoordinator.dismissToast()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: alertCoordinator.currentToast)
        .preferredColorScheme(themeManager.preferredColorScheme)
    }
}
