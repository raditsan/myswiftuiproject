//
//  ViewState.swift
//  MySwiftUIProject
//
//  Created by Feature Generator on 24/08/26.
//

import Foundation

/// Unified ViewState enum representing unidirectional UI state.
public enum ViewState<T: Equatable>: Equatable {
    case idle
    case loading
    case success(T)
    case empty
    case error(String)

    public var isLoading: Bool {
        if case .loading = self { return true }
        return false
    }

    public var value: T? {
        if case .success(let val) = self { return val }
        return nil
    }

    public var errorMessage: String? {
        if case .error(let msg) = self { return msg }
        return nil
    }
}
