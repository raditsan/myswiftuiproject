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
        case "light":
            return .light
        case "dark":
            return .dark
        default:
            return nil
        }
    }
    
    // Theme Colors
    public var primaryColor: Color {
        return .indigo
    }
    
    public var secondaryColor: Color {
        return .purple
    }
    
    public var gradient: LinearGradient {
        LinearGradient(
            gradient: Gradient(colors: [primaryColor, secondaryColor]),
            startPoint: .leading,
            endPoint: .trailing
        )
    }
}
