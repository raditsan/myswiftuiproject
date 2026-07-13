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
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (Build \(build))"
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
