//
//  AnalyticsService.swift
//  MySwiftUIProject
//
//  Created by Feature Generator on 24/08/26.
//

import Foundation

public final class AnalyticsService: AnalyticsServiceProtocol {
    public static let shared = AnalyticsService(providers: [ConsoleAnalyticsProvider()])

    private var providers: [AnalyticsProviderProtocol]
    private let lock = NSLock()

    public init(providers: [AnalyticsProviderProtocol] = [ConsoleAnalyticsProvider()]) {
        self.providers = providers
    }

    public func register(provider: AnalyticsProviderProtocol) {
        lock.lock()
        defer { lock.unlock() }
        self.providers.append(provider)
    }

    public func track(event: AnalyticsEvent) {
        lock.lock()
        let activeProviders = providers
        lock.unlock()

        for provider in activeProviders {
            provider.track(event: event)
        }
    }

    public func trackScreenView(name: String) {
        track(event: .screenView(name: name))
    }

    public func setUserProperty(key: String, value: String) {
        lock.lock()
        let activeProviders = providers
        lock.unlock()

        for provider in activeProviders {
            provider.setUserProperty(key: key, value: value)
        }
    }

    public func setUserId(_ userId: String?) {
        lock.lock()
        let activeProviders = providers
        lock.unlock()

        for provider in activeProviders {
            provider.setUserId(userId)
        }
    }
}
