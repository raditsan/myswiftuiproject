//
//  AppSpacing.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import SwiftUI

// MARK: - App Spacing Scale
//
// A fixed 4pt base grid. All layout values are multiples of 4.
//
// Usage (dot-syntax — recommended):
//   .padding(.appSpacing.cardPadding)
//   VStack(spacing: .appSpacing.sm) { ... }
//
// Usage (direct — for internal design system use):
//   AppSpacing.lg

public enum AppSpacing {

    // MARK: - Base Grid (4pt)

    /// 2pt — micro gap
    public static let xxs: CGFloat  = 2
    /// 4pt — tight gap
    public static let xs: CGFloat   = 4
    /// 8pt — small gap
    public static let sm: CGFloat   = 8
    /// 12pt — compact gap
    public static let md: CGFloat   = 12
    /// 16pt — standard gap
    public static let lg: CGFloat   = 16
    /// 20pt — comfortable padding
    public static let xl: CGFloat   = 20
    /// 24pt — section padding
    public static let xxl: CGFloat  = 24
    /// 32pt — large section gap
    public static let xxxl: CGFloat = 32
    /// 48pt — hero / header block gap
    public static let huge: CGFloat = 48

    // MARK: - Semantic Aliases

    public static let screenEdge: CGFloat      = lg
    public static let cardPadding: CGFloat     = xl
    public static let sectionGap: CGFloat      = xxl
    public static let fabPadding: CGFloat      = xxl
    public static let iconPadding: CGFloat     = md
    public static let listRowVertical: CGFloat = xs
    public static let fabBottom: CGFloat       = xxl
    public static let statsCardSpacing: CGFloat = lg
    public static let bodyLineSpacing: CGFloat = 6
}

// MARK: - CGFloat Extension (dot-syntax)

extension CGFloat {
    public struct AppSpacingNamespace {
        // Scale
        public let xxs: CGFloat              = AppSpacing.xxs
        public let xs: CGFloat               = AppSpacing.xs
        public let sm: CGFloat               = AppSpacing.sm
        public let md: CGFloat               = AppSpacing.md
        public let lg: CGFloat               = AppSpacing.lg
        public let xl: CGFloat               = AppSpacing.xl
        public let xxl: CGFloat              = AppSpacing.xxl
        public let xxxl: CGFloat             = AppSpacing.xxxl
        public let huge: CGFloat             = AppSpacing.huge
        // Semantic
        public let screenEdge: CGFloat       = AppSpacing.screenEdge
        public let cardPadding: CGFloat      = AppSpacing.cardPadding
        public let sectionGap: CGFloat       = AppSpacing.sectionGap
        public let fabPadding: CGFloat       = AppSpacing.fabPadding
        public let iconPadding: CGFloat      = AppSpacing.iconPadding
        public let listRowVertical: CGFloat  = AppSpacing.listRowVertical
        public let fabBottom: CGFloat        = AppSpacing.fabBottom
        public let statsCardSpacing: CGFloat = AppSpacing.statsCardSpacing
        public let bodyLineSpacing: CGFloat  = AppSpacing.bodyLineSpacing
    }

    /// Spacing tokens via dot-syntax.
    ///
    ///     .padding(.appSpacing.cardPadding)
    ///     VStack(spacing: .appSpacing.sm) { ... }
    public static let appSpacing = AppSpacingNamespace()
}

// MARK: - EdgeInsets Presets

public extension EdgeInsets {
    static var screenHorizontal: EdgeInsets {
        EdgeInsets(top: 0, leading: AppSpacing.screenEdge, bottom: 0, trailing: AppSpacing.screenEdge)
    }
    static var card: EdgeInsets {
        EdgeInsets(top: AppSpacing.xl, leading: AppSpacing.xl, bottom: AppSpacing.xl, trailing: AppSpacing.xl)
    }
}
