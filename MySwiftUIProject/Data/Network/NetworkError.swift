//
//  NetworkError.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public enum NetworkError: LocalizedError, Sendable {
    case invalidURL
    case badRequest
    case unauthorized
    case forbidden
    case notFound
    case serverError(statusCode: Int)
    case decodingError(Error)
    case unknown(Error)

    public var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL endpoint."
        case .badRequest: return "Bad request. Please verify query or parameters."
        case .unauthorized: return "Unauthorized access."
        case .forbidden: return "Access forbidden."
        case .notFound: return "Requested resource not found."
        case .serverError(let code): return "Server returned error status code: \(code)."
        case .decodingError(let error): return "Decoding response failed: \(error.localizedDescription)"
        case .unknown(let error): return error.localizedDescription
        }
    }
}

// Allow comparison of NetworkError in unit tests (excluding inner errors for ease)
extension NetworkError: Equatable {
    public static func == (lhs: NetworkError, rhs: NetworkError) -> Bool {
        switch (lhs, rhs) {
        case (.invalidURL, .invalidURL): return true
        case (.badRequest, .badRequest): return true
        case (.unauthorized, .unauthorized): return true
        case (.forbidden, .forbidden): return true
        case (.notFound, .notFound): return true
        case let (.serverError(lCode), .serverError(rCode)): return lCode == rCode
        case (.decodingError, .decodingError): return true
        case (.unknown, .unknown): return true
        default: return false
        }
    }
}
