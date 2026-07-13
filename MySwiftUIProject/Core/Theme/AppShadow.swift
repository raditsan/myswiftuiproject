//
//  AppShadow.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import SwiftUI

// MARK: - App Shadow Style

public struct AppShadowStyle {
    public let color:  Color
    public let radius: CGFloat
    public let x:      CGFloat
    public let y:      CGFloat
}

// MARK: - AppShadowStyle Extension (dot-syntax)
//
// Adding static members directly to AppShadowStyle enables clean dot-syntax
// in the .appShadow(_:) modifier — no need to prefix with AppShadow:
//
//   .appShadow(.card)    ← AppShadowStyle.card
//   .appShadow(.fab)     ← AppShadowStyle.fab
//   .appShadow(.brand)   ← AppShadowStyle.brand

extension AppShadowStyle {
    /// Subtle lift for content cards (black 3%, radius 8, y 4)
    public static let card   = AppShadow.card
    /// Standard elevation (black 6%, radius 6, y 3)
    public static let medium = AppShadow.medium
    /// Colored brand shadow — for FAB (indigo 40%, radius 8, y 4)
    public static let fab    = AppShadow.fab
    /// Tinted shadow for icon containers (indigo 30%, radius 8, y 4)
    public static let brand  = AppShadow.brand
    /// Heavy elevation for modals / sheets (black 12%, radius 16, y 8)
    public static let modal  = AppShadow.modal
    /// No shadow
    public static let none   = AppShadow.none
}

// MARK: - AppShadow (Preset Library)

public enum AppShadow {
    public static let card   = AppShadowStyle(color: AppColor.Shadow.card,   radius: 8,  x: 0, y: 4)
    public static let medium = AppShadowStyle(color: AppColor.Shadow.medium, radius: 6,  x: 0, y: 3)
    public static let fab    = AppShadowStyle(color: AppColor.Shadow.fab,    radius: 8,  x: 0, y: 4)
    public static let brand  = AppShadowStyle(color: AppColor.Shadow.brand,  radius: 8,  x: 0, y: 4)
    public static let modal  = AppShadowStyle(color: Color.black.opacity(0.12), radius: 16, x: 0, y: 8)
    public static let none   = AppShadowStyle(color: .clear, radius: 0, x: 0, y: 0)
}

// MARK: - View Modifier

public struct AppShadowModifier: ViewModifier {
    let style: AppShadowStyle
    public func body(content: Content) -> some View {
        content.shadow(color: style.color, radius: style.radius, x: style.x, y: style.y)
    }
}

public extension View {
    /// Applies a shadow preset.
    ///
    ///     view.appShadow(.card)
    ///     view.appShadow(.fab)
    func appShadow(_ style: AppShadowStyle) -> some View {
        modifier(AppShadowModifier(style: style))
    }
}
