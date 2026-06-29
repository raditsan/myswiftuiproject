//
//  AuthEndpoint.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public enum AuthEndpoint: APIEndpoint {
    case login(body: Data?)
    case logout
    case refreshToken(token: String)
    
    public var baseURL: URL {
        URL(string: "https://jsonplaceholder.typicode.com")! // Mock url
    }
    
    public var path: String {
        switch self {
        case .login:
            return "auth/login"
        case .logout:
            return "auth/logout"
        case .refreshToken:
            return "auth/refresh"
        }
    }
    
    public var method: HTTPMethod {
        switch self {
        case .login, .refreshToken:
            return .post
        case .logout:
            return .delete
        }
    }
    
    public var headers: [String: String]? {
        var baseHeaders = ["Content-Type": "application/json"]
        switch self {
        case .refreshToken(let token):
            baseHeaders["Authorization"] = "Bearer \(token)"
        default:
            break
        }
        return baseHeaders
    }
    
    public var queryItems: [URLQueryItem]? {
        return nil
    }
    
    public var body: Data? {
        switch self {
        case .login(let data):
            return data
        default:
            return nil
        }
    }
}
