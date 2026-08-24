//
//  AnalyticsProviderProtocol.swift
//  MySwiftUIProject
//
//  Created by Feature Generator on 24/08/26.
//

import Foundation

public protocol AnalyticsProviderProtocol: Sendable {
    func track(event: AnalyticsEvent)
    func setUserProperty(key: String, value: String)
    func setUserId(_ userId: String?)
}
