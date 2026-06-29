//
//  UserEndpoint.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public enum UserEndpoint: APIEndpoint {
    case getUserProfile(id: Int)
    case updateUserProfile(id: Int, body: Data?)
    
    public var baseURL: URL {
        URL(string: "https://jsonplaceholder.typicode.com")!
    }
    
    public var path: String {
        switch self {
        case .getUserProfile(let id):
            return "users/\(id)"
        case .updateUserProfile(let id, _):
            return "users/\(id)"
        }
    }
    
    public var method: HTTPMethod {
        switch self {
        case .getUserProfile:
            return .get
        case .updateUserProfile:
            return .put
        }
    }
    
    public var headers: [String: String]? {
        ["Content-Type": "application/json"]
    }
    
    public var queryItems: [URLQueryItem]? {
        return nil
    }
    
    public var body: Data? {
        switch self {
        case .updateUserProfile(_, let data):
            return data
        default:
            return nil
        }
    }
}
