//
//  RequestBuilder.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation
import UIKit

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
        
        let deviceId = UIDevice.current.identifierForVendor?.uuidString ?? "unknown"
        let deviceSystemVersion = UIDevice.current.systemVersion
        let deviceType = UIDevice.current.userInterfaceIdiom == .pad ? "tablet" : "phone"
        let deviceModel = UIDevice.current.model
        let deviceBrand = "Apple"

        let infoDict = Bundle.main.infoDictionary
        let version = infoDict?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        let build = infoDict?["CFBundleVersion"] as? String ?? "1"

        let appName = infoDict?["CFBundleName"] as? String ?? "MySwiftUIProject"
        let userAgent = "\(appName)/\(version) (\(deviceModel); iOS \(deviceSystemVersion))"
        let locale = UserDefaults.standard.string(forKey: "app_language") ?? Locale.current.languageCode ?? "en"

        let defaultHeaders: [String: String] = [
            "Accept": "application/json",
            "device-id": deviceId,
            "device-os": "ios",
            "device-os-version": deviceSystemVersion,
            "device-type": deviceType,
            "device-model": deviceModel,
            "device-brand": deviceBrand,
            "app-version": version,
            "app-build-version": build,
            "User-Agent": userAgent,
            "language": locale
        ]
        
        defaultHeaders.forEach { request.setValue($0.value, forHTTPHeaderField: $0.key) }
        
        endpoint.headers?.forEach { request.setValue($0.value, forHTTPHeaderField: $0.key) }

        return request
    }
}
