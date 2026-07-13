//
//  AppTypography.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import SwiftUI

// MARK: - App Typography
//
// Usage (dot-syntax — recommended):
//   .font(.appFont.headline)
//   .font(.appFont.body)
//
// Usage (modifier — recommended for complex cases):
//   Text("Hello").appFont(.headline)

public enum AppFont {

    // MARK: - Scale

    case largeTitle   // 34pt Bold
    case title        // 28pt Bold
    case title2       // 22pt Semibold
    case title3       // 20pt Semibold
    case headline     // 17pt Semibold
    case body         // 17pt Regular
    case callout      // 16pt Regular
    case subheadline  // 15pt Regular
    case footnote     // 13pt Regular
    case caption      // 12pt Regular
    case caption2     // 11pt Regular

    // MARK: - Resolve

    public var font: Font {
        switch self {
        case .largeTitle:  return .system(size: 34, weight: .bold,     design: .default)
        case .title:       return .system(size: 28, weight: .bold,     design: .default)
        case .title2:      return .system(size: 22, weight: .semibold, design: .default)
        case .title3:      return .system(size: 20, weight: .semibold, design: .default)
        case .headline:    return .system(size: 17, weight: .semibold, design: .default)
        case .body:        return .system(size: 17, weight: .regular,  design: .default)
        case .callout:     return .system(size: 16, weight: .regular,  design: .default)
        case .subheadline: return .system(size: 15, weight: .regular,  design: .default)
        case .footnote:    return .system(size: 13, weight: .regular,  design: .default)
        case .caption:     return .system(size: 12, weight: .regular,  design: .default)
        case .caption2:    return .system(size: 11, weight: .regular,  design: .default)
        }
    }
}

// MARK: - Font Extension (dot-syntax)

extension Font {
    public struct AppFontNamespace {
        public let largeTitle: Font  = AppFont.largeTitle.font
        public let title: Font       = AppFont.title.font
        public let title2: Font      = AppFont.title2.font
        public let title3: Font      = AppFont.title3.font
        public let headline: Font    = AppFont.headline.font
        public let body: Font        = AppFont.body.font
        public let callout: Font     = AppFont.callout.font
        public let subheadline: Font = AppFont.subheadline.font
        public let footnote: Font    = AppFont.footnote.font
        public let caption: Font     = AppFont.caption.font
        public let caption2: Font    = AppFont.caption2.font
    }

    /// Typography tokens via dot-syntax.
    ///
    ///     .font(.appFont.headline)
    ///     .font(.appFont.caption)
    public static let appFont = AppFontNamespace()
}

// MARK: - View Modifier: appFont (for complex usage)

public struct AppFontModifier: ViewModifier {
    let style: AppFont
    public func body(content: Content) -> some View {
        content.font(style.font)
    }
}

public extension View {
    /// Applies a typography token.
    ///
    ///     Text("Hello").appFont(.headline)
    func appFont(_ style: AppFont) -> some View {
        modifier(AppFontModifier(style: style))
    }
}

// MARK: - Semantic Text Style Modifiers

/// Uppercase, bold, brand-colored, footnote — for section headers.
///
///     Text("LANGUAGE").modifier(SectionHeaderStyle())
public struct SectionHeaderStyle: ViewModifier {
    public func body(content: Content) -> some View {
        content
            .font(AppFont.footnote.font)
            .fontWeight(.bold)
            .foregroundColor(AppColor.brand)
            .textCase(.uppercase)
    }
}

/// Caption-sized, brand-colored, bold, uppercase — for meta / ID labels.
///
///     Text("API CRUD Post #42").modifier(MetaLabelStyle())
public struct MetaLabelStyle: ViewModifier {
    public func body(content: Content) -> some View {
        content
            .font(AppFont.caption.font)
            .fontWeight(.bold)
            .foregroundColor(AppColor.brand)
            .textCase(.uppercase)
    }
}

public extension View {
    func sectionHeaderStyle() -> some View { modifier(SectionHeaderStyle()) }
    func metaLabelStyle() -> some View     { modifier(MetaLabelStyle()) }
}
