//
//  DomainError.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public enum DomainError: Error, LocalizedError, Sendable {
    case validationFailed(String)
    case businessRuleViolated(String)
    case unexpected(Error)
    
    public var errorDescription: String? {
        switch self {
        case .validationFailed(let reason):
            return "Validation failed: \(reason)"
        case .businessRuleViolated(let reason):
            return "Business rule violated: \(reason)"
        case .unexpected(let error):
            return error.localizedDescription
        }
    }
}
