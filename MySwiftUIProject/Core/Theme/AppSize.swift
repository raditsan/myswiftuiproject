//
//  AppSize.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import SwiftUI

// MARK: - App Size Tokens
//
// Usage (dot-syntax — recommended):
//   .frame(height: .appSize.imageCard)
//   .frame(width: .appSize.thumbnail, height: .appSize.thumbnail)

public enum AppSize {

    // MARK: - Image / Banner Heights

    public static let thumbnail: CGFloat        = 48
    public static let imageCard: CGFloat        = 200
    public static let imageBanner: CGFloat      = 280
    public static let imageStrip: CGFloat       = 160

    // MARK: - Button Heights

    public static let minTapTarget: CGFloat     = 44
    public static let button: CGFloat           = 50
    public static let buttonCompact: CGFloat    = 36
    public static let fab: CGFloat              = 56

    // MARK: - Navigation

    public static let navBar: CGFloat           = 44
    public static let navBarLarge: CGFloat      = 96

    // MARK: - Input Fields

    public static let textField: CGFloat        = 44
    public static let textEditor: CGFloat       = 120

    // MARK: - Card / Sheet

    public static let cardCompact: CGFloat      = 80
    public static let card: CGFloat             = 120
    public static let statsCard: CGFloat        = 72
    public static let sheetHandle: CGFloat      = 5
    public static let sheetHandleWidth: CGFloat = 36

    // MARK: - Divider

    public static let divider: CGFloat          = 0.5
    public static let dividerStandard: CGFloat  = 1
}

// MARK: - CGFloat Extension (dot-syntax)

extension CGFloat {
    public struct AppSizeNamespace {
        // Image
        public let thumbnail: CGFloat        = AppSize.thumbnail
        public let imageCard: CGFloat        = AppSize.imageCard
        public let imageBanner: CGFloat      = AppSize.imageBanner
        public let imageStrip: CGFloat       = AppSize.imageStrip
        // Button
        public let minTapTarget: CGFloat     = AppSize.minTapTarget
        public let button: CGFloat           = AppSize.button
        public let buttonCompact: CGFloat    = AppSize.buttonCompact
        public let fab: CGFloat              = AppSize.fab
        // Navigation
        public let navBar: CGFloat           = AppSize.navBar
        public let navBarLarge: CGFloat      = AppSize.navBarLarge
        // Input
        public let textField: CGFloat        = AppSize.textField
        public let textEditor: CGFloat       = AppSize.textEditor
        // Card
        public let cardCompact: CGFloat      = AppSize.cardCompact
        public let card: CGFloat             = AppSize.card
        public let statsCard: CGFloat        = AppSize.statsCard
        public let sheetHandle: CGFloat      = AppSize.sheetHandle
        public let sheetHandleWidth: CGFloat = AppSize.sheetHandleWidth
        // Divider
        public let divider: CGFloat          = AppSize.divider
        public let dividerStandard: CGFloat  = AppSize.dividerStandard
    }

    /// Size tokens via dot-syntax.
    ///
    ///     .frame(height: .appSize.imageCard)
    ///     .frame(minHeight: .appSize.textEditor)
    public static let appSize = AppSizeNamespace()
}
