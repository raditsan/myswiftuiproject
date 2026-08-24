//
//  DeepLinkHandler.swift
//  MySwiftUIProject
//
//  Created by Feature Generator on 24/08/26.
//

import Foundation

public struct DeepLinkHandler: Sendable {
    public init() {}

    /// Parses an incoming URL and resolves it to a matching AppRoute.
    /// Supports custom scheme (myswiftuiproject://) and Universal Links.
    public func parse(url: URL) -> AppRoute? {
        let pathComponents = url.pathComponents.filter { $0 != "/" }
        let host = url.host?.lowercased()

        // Handle myswiftuiproject://settings or https://app.com/settings
        if host == "settings" || pathComponents.first == "settings" {
            return .settings
        }

        // Handle myswiftuiproject://home or https://app.com/home
        if host == "home" || pathComponents.first == "home" {
            return .home
        }

        // Handle myswiftuiproject://booking/screen1
        if host == "booking" || pathComponents.first == "booking" {
            let screen = pathComponents.last ?? ""
            switch screen {
            case "screen2": return .booking(.screen2)
            default: return .booking(.screen1)
            }
        }

        // Handle myswiftuiproject://profile/screen1
        if host == "profile" || pathComponents.first == "profile" {
            return .profile(.screen1)
        }

        // Handle myswiftuiproject://support
        if host == "support" || pathComponents.first == "support" {
            return .support(.screen1)
        }

        // Handle myswiftuiproject://search
        if host == "search" || pathComponents.first == "search" {
            return .search(.screen1)
        }

        return nil
    }
}
