//
//  AnalyticsEvent.swift
//  MySwiftUIProject
//
//  Created by Feature Generator on 24/08/26.
//

import Foundation

public struct AnalyticsEvent: Sendable, Equatable {
    public let name: String
    public let parameters: [String: String]?

    public init(name: String, parameters: [String: String]? = nil) {
        self.name = name
        self.parameters = parameters
    }

    // MARK: - Common Predefined Events

    public static func screenView(name: String) -> AnalyticsEvent {
        AnalyticsEvent(
            name: "screen_view",
            parameters: ["screen_name": name]
        )
    }

    public static func buttonClick(name: String, screen: String? = nil) -> AnalyticsEvent {
        var params: [String: String] = ["button_name": name]
        if let screen = screen {
            params["screen_name"] = screen
        }
        return AnalyticsEvent(name: "button_click", parameters: params)
    }

    public static func apiFailure(endpoint: String, statusCode: Int) -> AnalyticsEvent {
        AnalyticsEvent(
            name: "api_failure",
            parameters: [
                "endpoint": endpoint,
                "status_code": String(statusCode)
            ]
        )
    }
}
