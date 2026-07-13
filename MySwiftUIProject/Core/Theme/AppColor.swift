//
//  AppColor.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import SwiftUI

// MARK: - App Color Palette
//
// Usage (dot-syntax — recommended):
//   .foregroundColor(.appColor.brand)
//   .foregroundColor(.appColor.text.secondary)
//   .background(.appColor.background.card)
//   .foregroundColor(.appColor.status.danger)
//
// Usage (direct — for internal design system use):
//   AppColor.brand

public enum AppColor {

    // MARK: - Brand

    public static let brand: Color  = .indigo
    public static let accent: Color = .purple

    public static let gradient = LinearGradient(
        colors: [brand, accent],
        startPoint: .leading,
        endPoint: .trailing
    )
    public static let gradientVertical = LinearGradient(
        colors: [brand, accent],
        startPoint: .top,
        endPoint: .bottom
    )

    // MARK: - Semantic Text

    public enum Text {
        public static let primary: Color   = Color.primary
        public static let secondary: Color = Color.secondary
        public static let disabled: Color  = Color(UIColor.tertiaryLabel)
        public static let onDark: Color    = .white
        public static let brand: Color     = AppColor.brand
        public static let danger: Color    = .red
    }

    // MARK: - Background

    public enum Background {
        public static let grouped: Color    = Color(UIColor.systemGroupedBackground)
        public static let card: Color       = Color(UIColor.secondarySystemGroupedBackground)
        public static let tertiary: Color   = Color(UIColor.tertiarySystemGroupedBackground)
        public static let fill: Color       = Color(UIColor.systemFill)
        public static let brandTint: Color  = AppColor.brand.opacity(0.10)
        public static let accentTint: Color = AppColor.accent.opacity(0.10)
    }

    // MARK: - Border

    public enum Border {
        public static let `default`: Color = Color(UIColor.separator)
        public static let subtle: Color    = Color(UIColor.opaqueSeparator).opacity(0.4)
        public static let brand: Color     = AppColor.brand.opacity(0.3)
    }

    // MARK: - Status

    public enum Status {
        public static let success: Color = .green
        public static let warning: Color = .orange
        public static let danger: Color  = .red
        public static let info: Color    = .blue
    }

    // MARK: - Shadow (raw color values used by AppShadow presets)

    public enum Shadow {
        public static let card: Color   = Color.black.opacity(0.03)
        public static let medium: Color = Color.black.opacity(0.06)
        public static let brand: Color  = AppColor.brand.opacity(0.30)
        public static let fab: Color    = AppColor.brand.opacity(0.40)
    }
}

// MARK: - Color Extension (dot-syntax)

extension Color {

    // MARK: - Namespaces

    public struct AppColorNamespace {
        // Brand
        public let brand: Color  = AppColor.brand
        public let accent: Color = AppColor.accent

        // Text colors
        public struct TextNamespace {
            public let primary: Color   = AppColor.Text.primary
            public let secondary: Color = AppColor.Text.secondary
            public let disabled: Color  = AppColor.Text.disabled
            public let onDark: Color    = AppColor.Text.onDark
            public let brand: Color     = AppColor.Text.brand
            public let danger: Color    = AppColor.Text.danger
        }
        public let text = TextNamespace()

        // Background colors
        public struct BackgroundNamespace {
            public let grouped: Color    = AppColor.Background.grouped
            public let card: Color       = AppColor.Background.card
            public let tertiary: Color   = AppColor.Background.tertiary
            public let fill: Color       = AppColor.Background.fill
            public let brandTint: Color  = AppColor.Background.brandTint
            public let accentTint: Color = AppColor.Background.accentTint
        }
        public let background = BackgroundNamespace()

        // Border colors
        public struct BorderNamespace {
            public let subtle: Color = AppColor.Border.subtle
            public let brand: Color  = AppColor.Border.brand
        }
        public let border = BorderNamespace()

        // Status colors
        public struct StatusNamespace {
            public let success: Color = AppColor.Status.success
            public let warning: Color = AppColor.Status.warning
            public let danger: Color  = AppColor.Status.danger
            public let info: Color    = AppColor.Status.info
        }
        public let status = StatusNamespace()
    }

    /// Color tokens via dot-syntax.
    ///
    ///     .foregroundColor(.appColor.brand)
    ///     .foregroundColor(.appColor.text.secondary)
    ///     .background(.appColor.background.card)
    ///     .foregroundColor(.appColor.status.danger)
    public static let appColor = AppColorNamespace()
}
