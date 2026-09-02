//
//  DeeplinkLoaderViewModel.swift
//  MySwiftUIProject
//
//  Created by raditsan on 02/09/26.
//

import Combine
import Foundation

@MainActor
public final class DeeplinkLoaderViewModel: ObservableObject {
    @Published public var isLoading: Bool = true
    @Published public var loadingMessage: String = "Memuat data..."
    @Published public var errorMessage: String?

    public let flow: any DeeplinkFlow

    public init(flow: any DeeplinkFlow) {
        self.flow = flow
    }

    public convenience init(entryPoint: DeeplinkEntryPoint = .general) {
        self.init(flow: DeeplinkFlowFactory.makeFlow(for: entryPoint))
    }

    public func execute(router: AppRouter) async {
        await flow.execute(router: router) { [weak self] action in
            self?.apply(action)
        }
    }

    public func retry(router: AppRouter) {
        Task {
            await execute(router: router)
        }
    }

    private func apply(_ action: DeeplinkFlowUIAction) {
        switch action {
        case let .setLoading(isLoading, message):
            self.isLoading = isLoading
            if let message = message {
                self.loadingMessage = message
            }
        case let .setError(error):
            self.errorMessage = error
        }
    }
}
