//
//  SplashViewModel.swift
//  MySwiftUIProject
//
//  Created by Feature Generator on 24/08/26.
//

import Foundation
import Combine

@MainActor
public final class SplashViewModel: ObservableObject {
    @Published public var isAnimating = false

    public init() {}

    public func onAppear(router: AppRouter) {
        isAnimating = true

        Task {
            // Simulate initial app bootstrap / delay (1.5s)
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            router.setRootView(to: .home)
        }
    }
}
