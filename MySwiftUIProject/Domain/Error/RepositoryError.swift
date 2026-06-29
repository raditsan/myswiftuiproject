//
//  RepositoryError.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public enum RepositoryError: Error, LocalizedError, Sendable {
    case notFound
    case saveFailed(Error)
    case deleteFailed(Error)
    case remoteError(NetworkError)
    case localError(Error)
    
    public var errorDescription: String? {
        switch self {
        case .notFound:
            return "Requested data was not found."
        case .saveFailed(let error):
            return "Failed to save data: \(error.localizedDescription)"
        case .deleteFailed(let error):
            return "Failed to delete data: \(error.localizedDescription)"
        case .remoteError(let error):
            return "Remote source error: \(error.localizedDescription)"
        case .localError(let error):
            return "Local storage error: \(error.localizedDescription)"
        }
    }
}
