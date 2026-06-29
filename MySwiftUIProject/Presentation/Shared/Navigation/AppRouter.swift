//
//  AppRouter.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import SwiftUI
import UIKit
import Combine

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

@MainActor
public final class AppRouter: ObservableObject {
    public let navigationController: UINavigationController
    
    @AppStorage("app_language") var appLanguage: String = "en"
    @AppStorage("app_theme") var appTheme: String = "system"
    
    public init() {
        self.navigationController = UINavigationController()
    }
    
    public var preferredColorScheme: ColorScheme? {
        switch appTheme {
        case "light":
            return .light
        case "dark":
            return .dark
        default:
            return nil
        }
    }
    
    public func setRootView<Content: View>(_ view: Content) {
        let hosted = viewWithEnvironment(view)
        let hosting = UIHostingController(rootView: hosted)
        navigationController.setViewControllers([hosting], animated: false)
    }
    
    public func navigate(to route: AppRoute) {
        let targetView = view(for: route)
        let hosted = viewWithEnvironment(targetView)
        let hosting = UIHostingController(rootView: hosted)
        navigationController.pushViewController(hosting, animated: true)
    }
    
    public func pop() {
        navigationController.popViewController(animated: true)
    }
    
    public func presentSheet(_ sheet: AppSheet) {
        let targetView = view(for: sheet)
        let hosted = viewWithEnvironment(targetView)
        let hosting = UIHostingController(rootView: hosted)
        navigationController.present(hosting, animated: true)
    }
    
    public func presentFullScreenCover(_ cover: AppFullScreenCover) {
        let targetView = view(for: cover)
        let hosted = viewWithEnvironment(targetView)
        let hosting = UIHostingController(rootView: hosted)
        hosting.modalPresentationStyle = .fullScreen
        navigationController.present(hosting, animated: true)
    }
    
    public func dismissModal() {
        navigationController.dismiss(animated: true)
    }
    
    @ViewBuilder
    private func viewWithEnvironment<Content: View>(_ content: Content) -> some View {
        content
            .environmentObject(self)
            .environment(\.locale, Locale(identifier: appLanguage))
            .preferredColorScheme(preferredColorScheme)
    }
    
    @ViewBuilder
    public func view(for route: AppRoute) -> some View {
        switch route {
        case .settings:
            LazyView(SettingsView())
        case .postDetail(let post):
            LazyView({
                let detailViewModel = PostDetailViewModel(post: post)
                return PostDetailView(viewModel: detailViewModel)
            }())
        }
    }
    
    @ViewBuilder
    public func view(for sheet: AppSheet) -> some View {
        switch sheet {
        case .placeholder:
            EmptyView()
        }
    }
    
    @ViewBuilder
    public func view(for cover: AppFullScreenCover) -> some View {
        switch cover {
        case .fullScreenImage(let image):
            FullScreenImageView(uiImage: image)
        }
    }
}

// MARK: - Navigation Controller Container for SwiftUI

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

// MARK: - Lazy View Wrapper for SwiftUI Navigation Links

public struct LazyView<Content: View>: View {
    private let build: () -> Content
    
    public init(_ build: @autoclosure @escaping () -> Content) {
        self.build = build
    }
    
    public var body: some View {
        build()
    }
}
