//
//  RequestBuilder.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public protocol RequestBuilder: Sendable {
    func build(from endpoint: APIEndpoint) throws -> URLRequest
}

public final class DefaultRequestBuilder: RequestBuilder {
    public init() {}
    
    public func build(from endpoint: APIEndpoint) throws -> URLRequest {
        var urlString = endpoint.baseURL.absoluteString
        if !urlString.hasSuffix("/") && !endpoint.path.hasPrefix("/") {
            urlString += "/"
        }
        urlString += endpoint.path
        
        guard var components = URLComponents(string: urlString) else {
            throw NetworkError.invalidURL
        }
        
        if let queryItems = endpoint.queryItems, !queryItems.isEmpty {
            components.queryItems = queryItems
        }
        
        guard let url = components.url else {
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.httpBody = endpoint.body
        
        endpoint.headers?.forEach { request.setValue($0.value, forHTTPHeaderField: $0.key) }
        
        return request
    }
}
