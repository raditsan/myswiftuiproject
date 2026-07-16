//
//  ViewFactory.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import SwiftUI

// MARK: - AppViewFactory

/// Responsible for building Views with their ViewModels.
/// Uses @ViewBuilder to return concrete, type-safe `some View` — no AnyView needed.
@MainActor
public final class AppViewFactory {

    public init() {}

    @ViewBuilder
    public func makeHomeView() -> some View {
        HomeView()
    }

    @ViewBuilder
    public func makePostDetailView(post: PostEntity) -> some View {
        PostDetailView(viewModel: PostDetailViewModel(post: post))
    }

    @ViewBuilder
    public func makeSettingsView() -> some View {
        SettingsView(viewModel: SettingsViewModel())
    }

    @ViewBuilder
    public func makeScreenA() -> some View {
        ScreenA()
    }

    @ViewBuilder
    public func makeScreenB() -> some View {
        ScreenB()
    }

    @ViewBuilder
    public func makeScreenC() -> some View {
        ScreenC()
    }

    @ViewBuilder
    public func makeScreenD() -> some View {
        ScreenD()
    }
}
