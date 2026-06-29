//
//  DocumentEndpoint.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public enum DocumentEndpoint: APIEndpoint {
    case getDocuments
    case uploadDocument(filename: String, fileData: Data)
    
    public var baseURL: URL {
        URL(string: "https://jsonplaceholder.typicode.com")!
    }
    
    public var path: String {
        switch self {
        case .getDocuments:
            return "documents"
        case .uploadDocument:
            return "documents/upload"
        }
    }
    
    public var method: HTTPMethod {
        switch self {
        case .getDocuments:
            return .get
        case .uploadDocument:
            return .post
        }
    }
    
    public var headers: [String: String]? {
        switch self {
        case .uploadDocument:
            return ["Content-Type": "application/octet-stream"]
        default:
            return ["Content-Type": "application/json"]
        }
    }
    
    public var queryItems: [URLQueryItem]? {
        return nil
    }
    
    public var body: Data? {
        switch self {
        case .uploadDocument(_, let data):
            return data
        default:
            return nil
        }
    }
}
