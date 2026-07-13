//
//  ThemeManager.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import SwiftUI
import Combine

@MainActor
public final class ThemeManager: ObservableObject {
    public static let shared = ThemeManager()

    @AppStorage("app_theme") public var appTheme: String = "system"

    private init() {}

    public var preferredColorScheme: ColorScheme? {
        switch appTheme {
        case "light": return .light
        case "dark":  return .dark
        default:      return nil
        }
    }

    // MARK: - Brand Colors (proxy to AppColor)

    public var primaryColor: Color    { AppColor.brand }
    public var accentColor:  Color    { AppColor.accent }
    public var gradient:     LinearGradient { AppColor.gradient }
}
