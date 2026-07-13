//
//  AppRouter.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import SwiftUI
import UIKit
import Combine

// MARK: - App Routes

public enum AppRoute: Identifiable, Hashable {
    case settings
    case postDetail(Post)

    public var id: String {
        switch self {
        case .settings:
            return "settings"
        case .postDetail(let post):
            return "detail-\(post.id)"
        }
    }
}

public enum AppSheet: Identifiable {
    case placeholder

    public var id: String {
        switch self {
        case .placeholder:
            return "placeholder"
        }
    }
}

public enum AppFullScreenCover: Identifiable {
    case fullScreenImage(UIImage?)

    public var id: String {
        return "fullScreenImage"
    }
}

// MARK: - AppRouter

/// Responsible ONLY for navigation mechanics (push, pop, present, dismiss).
/// View construction is delegated to `AppViewFactory`.
/// No AnyView: generic helpers infer the exact View type at each call site.
@MainActor
public final class AppRouter: ObservableObject {
    public let navigationController: UINavigationController

    private let viewFactory: AppViewFactory

    @AppStorage("app_language") var appLanguage: String = "en"
    @AppStorage("app_theme") var appTheme: String = "system"

    public init(viewFactory: AppViewFactory) {
        self.navigationController = UINavigationController()
        self.viewFactory = viewFactory
    }

    public var preferredColorScheme: ColorScheme? {
        switch appTheme {
        case "light": return .light
        case "dark":  return .dark
        default:      return nil
        }
    }

    // MARK: - Root

    public func setRootView<V: View>(_ view: V) {
        let hosting = UIHostingController(rootView: addEnvironment(to: view))
        navigationController.setViewControllers([hosting], animated: false)
    }

    // MARK: - Navigation

    public func navigate(to route: AppRoute) {
        switch route {
        case .settings:
            push(viewFactory.makeSettingsView())
        case .postDetail(let post):
            push(viewFactory.makePostDetailView(post: post))
        }
    }

    public func pop() {
        navigationController.popViewController(animated: true)
    }

    // MARK: - Sheet / FullScreenCover

    public func presentSheet(_ sheet: AppSheet) {
        switch sheet {
        case .placeholder:
            break
        }
    }

    public func presentFullScreenCover(_ cover: AppFullScreenCover) {
        switch cover {
        case .fullScreenImage(let image):
            present(FullScreenImageView(uiImage: image), style: .fullScreen)
        }
    }

    public func dismissModal() {
        navigationController.dismiss(animated: true)
    }

    // MARK: - Private Generic Helpers (no AnyView)

    /// Pushes any concrete View onto the navigation stack.
    /// The generic type `V` is inferred at each call site — no type erasure needed.
    private func push<V: View>(_ view: V, animated: Bool = true) {
        let hosting = UIHostingController(rootView: addEnvironment(to: view))
        navigationController.pushViewController(hosting, animated: animated)
    }

    /// Presents any concrete View modally.
    private func present<V: View>(_ view: V, style: UIModalPresentationStyle = .automatic) {
        let hosting = UIHostingController(rootView: addEnvironment(to: view))
        hosting.modalPresentationStyle = style
        navigationController.present(hosting, animated: true)
    }

    /// Injects shared environment values into any View.
    /// Returns a concrete `some View` — compiler resolves the exact type at each call site.
    private func addEnvironment<V: View>(to content: V) -> some View {
        content
            .environmentObject(self)
            .environment(\.locale, Locale(identifier: appLanguage))
            .preferredColorScheme(preferredColorScheme)
    }
}

// MARK: - NavigationControllerContainer

public struct NavigationControllerContainer: UIViewControllerRepresentable {
    let navigationController: UINavigationController

    public init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }

    public func makeUIViewController(context: Context) -> UINavigationController {
        return navigationController
    }

    public func updateUIViewController(_ uiViewController: UINavigationController, context: Context) {}
}

// MARK: - LazyView

public struct LazyView<Content: View>: View {
    private let build: () -> Content

    public init(_ build: @autoclosure @escaping () -> Content) {
        self.build = build
    }

    public var body: some View {
        build()
    }
}
