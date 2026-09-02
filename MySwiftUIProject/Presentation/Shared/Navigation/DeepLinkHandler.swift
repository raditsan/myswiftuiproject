//
//  DeepLinkHandler.swift
//  MySwiftUIProject
//
//  Created by raditsan on 24/08/26.
//

import Foundation

public struct DeepLinkHandler: Sendable {
    /// All registered route types that support deeplink resolution.
    /// `AppRoute` handles global routes (home, settings, post).
    /// Add modular route types here after implementing `deepLinkHost` and `deepLinkResolve`.
    private static let registeredRoutes: [any AppRouteType.Type] = [
        AppRoute.self,
        BookingRoute.self
    ]

    public init() {}

    /// Parses an incoming URL and resolves it to a matching AppRoute.
    /// Supports custom scheme (myswiftuiproject://) and Universal Links.
    public func parse(url: URL) -> AppRoute? {
        let host = url.host?.lowercased()
        let pathComponents = url.pathComponents.filter { $0 != "/" }

        // Build unified path: [host, ...pathComponents] for custom scheme,
        // or just pathComponents for universal links.
        let fullPath: [String]
        if let host, !pathComponents.contains(host) {
            fullPath = [host] + pathComponents
        } else {
            fullPath = pathComponents
        }

        for route in Self.registeredRoutes {
            if let resolved = route.deepLinkResolve(pathComponents: fullPath) {
                return resolved
            }
        }

        return nil
    }
}
