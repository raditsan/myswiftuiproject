//
//  DesignSystem.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import SwiftUI

// MARK: - Design System Entry Point
//
// All tokens are accessible via dot-syntax on their respective Swift types:
//
// ┌────────────────┬───────────────────────────────────────────────────┐
// │ Token          │ Dot-syntax Usage                                  │
// ├────────────────┼───────────────────────────────────────────────────┤
// │ Color          │ .foregroundColor(.appColor.brand)                 │
// │                │ .foregroundColor(.appColor.text.secondary)        │
// │                │ .background(.appColor.background.card)            │
// ├────────────────┼───────────────────────────────────────────────────┤
// │ Font           │ .font(.appFont.headline)                          │
// │                │ .font(.appFont.caption)                           │
// ├────────────────┼───────────────────────────────────────────────────┤
// │ CGFloat Spacing│ .padding(.appSpacing.cardPadding)                 │
// │                │ VStack(spacing: .appSpacing.sm)                   │
// ├────────────────┼───────────────────────────────────────────────────┤
// │ CGFloat Radius │ .cornerRadius(.appRadius.card)                    │
// │                │ RoundedRectangle(cornerRadius: .appRadius.button) │
// ├────────────────┼───────────────────────────────────────────────────┤
// │ CGFloat Size   │ .frame(height: .appSize.imageCard)                │
// │                │ .frame(minHeight: .appSize.textEditor)            │
// ├────────────────┼───────────────────────────────────────────────────┤
// │ Shadow         │ .appShadow(.card)                                 │
// │                │ .appShadow(.fab)                                  │
// ├────────────────┼───────────────────────────────────────────────────┤
// │ Animation      │ withAnimation(.appAnimation.spring) { ... }       │
// │                │ .animation(.appAnimation.fast, value: x)          │
// └────────────────┴───────────────────────────────────────────────────┘

// MARK: - Card Style

/// Standard card: padding + background + corner radius + shadow.
///
///     VStack { ... }.appCardStyle()
public struct AppCardModifier: ViewModifier {
    public func body(content: Content) -> some View {
        content
            .padding(.appSpacing.cardPadding)
            .background(Color.appColor.background.card)
            .cornerRadius(.appRadius.card)
            .appShadow(.card)
    }
}

// MARK: - Screen Background

/// Standard grouped screen background.
///
///     ZStack { ... }.appScreenBackground()
public struct AppScreenBackgroundModifier: ViewModifier {
    public func body(content: Content) -> some View {
        content
            .background(AppColor.Background.grouped.ignoresSafeArea())
    }
}

// MARK: - Icon Container

/// Tinted rounded-square icon container.
///
///     Image(systemName: "star").appIconContainer()
///     Image(systemName: "star").appIconContainer(size: .appSize.thumbnail, color: .appColor.brand)
public struct AppIconContainerModifier: ViewModifier {
    let size:  CGFloat
    let color: Color

    public func body(content: Content) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.25)
                .fill(color.opacity(0.12))
                .frame(width: size, height: size)
            content
                .foregroundColor(color)
        }
    }
}

// MARK: - FAB Style

/// Brand gradient pill — Floating Action Button style.
///
///     HStack { Image(...); Text("New Post") }.appFABStyle()
public struct AppFABModifier: ViewModifier {
    public func body(content: Content) -> some View {
        content
            .font(.appFont.headline)
            .foregroundColor(.appColor.text.onDark)
            .padding(.horizontal, .appSpacing.xxl)
            .padding(.vertical, .appSpacing.md + .appSpacing.xs)
            .background(AppColor.gradient)
            .cornerRadius(.appRadius.button)
            .appShadow(.fab)
    }
}

// MARK: - Primary Button Style

/// Solid brand-color pill — for primary action buttons.
///
///     Text("Create Post").appPrimaryButtonStyle()
public struct AppPrimaryButtonModifier: ViewModifier {
    public func body(content: Content) -> some View {
        content
            .font(.appFont.headline)
            .foregroundColor(.appColor.text.onDark)
            .padding(.horizontal, .appSpacing.xxl)
            .padding(.vertical, .appSpacing.md)
            .background(Color.appColor.brand)
            .cornerRadius(.appRadius.button)
            .appShadow(.brand)
    }
}

// MARK: - View Extensions

public extension View {
    func appCardStyle() -> some View {
        modifier(AppCardModifier())
    }

    func appScreenBackground() -> some View {
        modifier(AppScreenBackgroundModifier())
    }

    func appFABStyle() -> some View {
        modifier(AppFABModifier())
    }

    func appPrimaryButtonStyle() -> some View {
        modifier(AppPrimaryButtonModifier())
    }

    /// Wraps the view in a tinted rounded-square icon container.
    func appIconContainer(
        size: CGFloat = AppIconContainer.md,
        color: Color = AppColor.brand
    ) -> some View {
        modifier(AppIconContainerModifier(size: size, color: color))
    }
}
