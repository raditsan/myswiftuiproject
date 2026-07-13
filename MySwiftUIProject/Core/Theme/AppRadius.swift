//
//  AppRadius.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import SwiftUI

// MARK: - App Corner Radius Scale
//
// Usage (dot-syntax — recommended):
//   .cornerRadius(.appRadius.card)
//   .clipShape(RoundedRectangle(cornerRadius: .appRadius.button))

public enum AppRadius {

    // MARK: - Scale

    /// 4pt — subtle rounding (tags, small badges)
    public static let xs: CGFloat   = 4
    /// 8pt — small components (chips, icon backgrounds)
    public static let sm: CGFloat   = 8
    /// 10pt — thumbnails, small image frames
    public static let md: CGFloat   = 10
    /// 12pt — stats cards, compact cards
    public static let lg: CGFloat   = 12
    /// 16pt — content cards, image banners
    public static let xl: CGFloat   = 16
    /// 24pt — bottom sheets, modal cards
    public static let xxl: CGFloat  = 24
    /// 30pt — FAB
    public static let fab: CGFloat  = 30
    /// 999pt — fully circular / pill
    public static let full: CGFloat = 999

    // MARK: - Semantic Aliases

    public static let card: CGFloat          = xl
    public static let thumbnail: CGFloat     = md
    public static let button: CGFloat        = fab
    public static let chip: CGFloat          = sm
    public static let iconContainer: CGFloat = lg
    public static let input: CGFloat         = lg
    public static let sheet: CGFloat         = xxl
}

// MARK: - CGFloat Extension (dot-syntax)

extension CGFloat {
    public struct AppRadiusNamespace {
        // Scale
        public let xs: CGFloat   = AppRadius.xs
        public let sm: CGFloat   = AppRadius.sm
        public let md: CGFloat   = AppRadius.md
        public let lg: CGFloat   = AppRadius.lg
        public let xl: CGFloat   = AppRadius.xl
        public let xxl: CGFloat  = AppRadius.xxl
        public let fab: CGFloat  = AppRadius.fab
        public let full: CGFloat = AppRadius.full
        // Semantic
        public let card: CGFloat          = AppRadius.card
        public let thumbnail: CGFloat     = AppRadius.thumbnail
        public let button: CGFloat        = AppRadius.button
        public let chip: CGFloat          = AppRadius.chip
        public let iconContainer: CGFloat = AppRadius.iconContainer
        public let input: CGFloat         = AppRadius.input
        public let sheet: CGFloat         = AppRadius.sheet
    }

    /// Radius tokens via dot-syntax.
    ///
    ///     .cornerRadius(.appRadius.card)
    ///     .clipShape(RoundedRectangle(cornerRadius: .appRadius.button))
    public static let appRadius = AppRadiusNamespace()
}
