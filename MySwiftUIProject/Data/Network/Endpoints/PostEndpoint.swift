//
//  PostEndpoint.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public enum PostEndpoint: APIEndpoint {
    case getPosts
    case getPostDetail(id: Int)
    case createPost(body: Data?)
    case updatePost(id: Int, body: Data?)
    case deletePost(id: Int)
    
    public var baseURL: URL {
        URL(string: "https://jsonplaceholder.typicode.com")!
    }
    
    public var path: String {
        switch self {
        case .getPosts:
            return "posts"
        case .getPostDetail(let id):
            return "posts/\(id)"
        case .createPost:
            return "posts"
        case .updatePost(let id, _):
            return "posts/\(id)"
        case .deletePost(let id):
            return "posts/\(id)"
        }
    }
    
    public var method: HTTPMethod {
        switch self {
        case .getPosts, .getPostDetail:
            return .get
        case .createPost:
            return .post
        case .updatePost:
            return .put
        case .deletePost:
            return .delete
        }
    }
    
    public var headers: [String: String]? {
        ["Content-Type": "application/json; charset=UTF-8"]
    }
    
    public var queryItems: [URLQueryItem]? {
        switch self {
        case .getPosts:
            // Limit mock list to 10 items for optimal screen presentation
            return [URLQueryItem(name: "_limit", value: "10")]
        default:
            return nil
        }
    }
    
    public var body: Data? {
        switch self {
        case .createPost(let data), .updatePost(_, let data):
            return data
        default:
            return nil
        }
    }
}
