//
//  DeeplinkFlow.swift
//  MySwiftUIProject
//
//  Created by raditsan on 02/09/26.
//

import Foundation
import SwiftUI

// MARK: - Flow UI Actions & Types

public typealias DeeplinkFlowUpdate = @Sendable @MainActor (DeeplinkFlowUIAction) -> Void

public enum DeeplinkFlowUIAction: Sendable {
    case setLoading(Bool, message: String? = nil)
    case setError(String?)
}

// MARK: - Flow Protocol

@MainActor
public protocol DeeplinkFlow {
    func execute(router: AppRouter, update: @escaping DeeplinkFlowUpdate) async
}

// MARK: - Flow Entry Points

public enum DeeplinkEntryPoint: Sendable, Hashable {
    case general
    case post(id: Int)
    case booking(id: String)
    case custom(name: String)
}
