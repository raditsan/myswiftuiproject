//
//  AnalyticsServiceProtocol.swift
//  MySwiftUIProject
//
//  Created by Feature Generator on 24/08/26.
//

import Foundation

public protocol AnalyticsServiceProtocol: Sendable {
    func register(provider: AnalyticsProviderProtocol)
    func track(event: AnalyticsEvent)
    func trackScreenView(name: String)
    func setUserProperty(key: String, value: String)
    func setUserId(_ userId: String?)
}
