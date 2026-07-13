//
//  AppAnimation.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import SwiftUI

// MARK: - App Animation Tokens
//
// Usage (dot-syntax — recommended):
//   withAnimation(.appAnimation.spring) { ... }
//   .animation(.appAnimation.fast, value: isPressed)

public enum AppAnimation {

    // MARK: - Durations

    public static let microDuration: Double    = 0.10
    public static let fastDuration: Double     = 0.15
    public static let standardDuration: Double = 0.25
    public static let mediumDuration: Double   = 0.35
    public static let slowDuration: Double     = 0.50

    // MARK: - Presets

    public static let micro: Animation       = .easeInOut(duration: microDuration)
    public static let fast: Animation        = .easeInOut(duration: fastDuration)
    public static let standard: Animation    = .easeInOut(duration: standardDuration)
    public static let spring: Animation      = .spring(response: 0.35, dampingFraction: 0.7)
    public static let gentleSpring: Animation = .spring(response: 0.45, dampingFraction: 0.85)
    public static let slow: Animation        = .easeInOut(duration: slowDuration)
    public static let none: Animation        = .linear(duration: 0)
}

// MARK: - Animation Extension (dot-syntax)

extension Animation {
    public struct AppAnimationNamespace {
        public let micro: Animation        = AppAnimation.micro
        public let fast: Animation         = AppAnimation.fast
        public let standard: Animation     = AppAnimation.standard
        public let spring: Animation       = AppAnimation.spring
        public let gentleSpring: Animation = AppAnimation.gentleSpring
        public let slow: Animation         = AppAnimation.slow
        public let none: Animation         = AppAnimation.none
    }

    /// Animation tokens via dot-syntax.
    ///
    ///     withAnimation(.appAnimation.spring) { ... }
    ///     .animation(.appAnimation.fast, value: isPressed)
    public static let appAnimation = AppAnimationNamespace()
}
