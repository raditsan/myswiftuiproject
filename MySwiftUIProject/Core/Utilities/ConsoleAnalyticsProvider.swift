//
//  ConsoleAnalyticsProvider.swift
//  MySwiftUIProject
//
//  Created by Feature Generator on 24/08/26.
//

import Foundation

public final class ConsoleAnalyticsProvider: AnalyticsProviderProtocol {
    public init() {}

    public func track(event: AnalyticsEvent) {
        let paramsString = event.parameters?.map { "\($0.key): \($0.value)" }.joined(separator: ", ") ?? "none"
        AppLogger.shared.info("📊 [Analytics] Event: '\(event.name)' | Params: [\(paramsString)]", category: .general)
    }

    public func setUserProperty(key: String, value: String) {
        AppLogger.shared.info("👤 [Analytics] User Property: '\(key)' = '\(value)'", category: .general)
    }

    public func setUserId(_ userId: String?) {
        let idStr = userId ?? "nil (logged out)"
        AppLogger.shared.info("🆔 [Analytics] User ID set to '\(idStr)'", category: .general)
    }
}
