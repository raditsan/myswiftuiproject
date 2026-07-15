//
//  SettingsViewModel.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Combine
import SwiftUI

@MainActor
public final class SettingsViewModel: ObservableObject {

    @AppStorage("app_language") public var appLanguage: String = "en"
    @AppStorage("app_theme") public var appTheme: String = "system"

    @Published public var alertMessage: String = ""
    @Published public var isShowingAlert: Bool = false

    public var appVersionAndBuild: String {
        "\(Bundle.main.appVersion) (Build \(Bundle.main.buildNumber))"
    }

    public init() {}

    public func selectLanguage(_ language: String) {
        withAnimation {
            appLanguage = language
        }
    }

    public func selectTheme(_ theme: String) {
        withAnimation {
            appTheme = theme
        }
    }
}
