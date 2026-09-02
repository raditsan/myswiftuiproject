//
//  DefaultDeeplinkFlow.swift
//  MySwiftUIProject
//
//  Created by raditsan on 02/09/26.
//

import Foundation

/// Fallback Flow umum
@MainActor
public final class DefaultDeeplinkFlow: DeeplinkFlow {
    public init() {}

    public func execute(router: AppRouter, update: @escaping DeeplinkFlowUpdate) async {
        update(.setLoading(true, message: "Memproses link..."))
        update(.setError(nil))

        try? await Task.sleep(nanoseconds: 600_000_000)

        update(.setLoading(false, message: nil))
        router.navigate(to: .home)
    }
}
