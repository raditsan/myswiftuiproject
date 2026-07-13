//
//  AppIcon.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import SwiftUI

// MARK: - App Icon Scale
//
// Standardizes SF Symbol sizes across the app.
//
// Usage:
//   Image(systemName: "gear").appIconSize(.md)

public enum AppIconSize {
    /// 12pt — inline micro icon
    case xs
    /// 16pt — small badge / accessory icon
    case sm
    /// 20pt — list row accessory (default)
    case md
    /// 24pt — toolbar icon
    case lg
    /// 30pt — FAB icon
    case xl
    /// 44pt — feature icon inside a card
    case xxl
    /// 56pt — empty state illustration
    case hero

    public var value: CGFloat {
        switch self {
        case .xs:   return 12
        case .sm:   return 16
        case .md:   return 20
        case .lg:   return 24
        case .xl:   return 30
        case .xxl:  return 44
        case .hero: return 56
        }
    }

    public var font: Font {
        .system(size: value)
    }
}

// MARK: - View Modifier

public extension View {
    /// Applies a standardized icon font size from the design system.
    ///
    ///     Image(systemName: "gear").appIconSize(.lg)
    func appIconSize(_ size: AppIconSize) -> some View {
        self.font(size.font)
    }
}

// MARK: - Icon Container Sizes

public enum AppIconContainer {
    /// Small icon container (32 × 32)
    public static let sm: CGFloat  = 32
    /// Medium icon container (48 × 48) — list row thumbnail
    public static let md: CGFloat  = 48
    /// Large icon container (64 × 64)
    public static let lg: CGFloat  = 64
    /// XL icon container (90 × 90) — settings header
    public static let xl: CGFloat  = 90
    /// Hero icon container (120 × 120) — empty state
    public static let hero: CGFloat = 120
}
