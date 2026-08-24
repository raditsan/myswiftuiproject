//
//  ShutterButtonStyle.swift
//  MySwiftUIProject
//
//  Created by raditsan on 24/08/26.
//

import SwiftUI

// MARK: - Shutter Button Style

public struct ShutterButtonStyle: ButtonStyle {
    public init() {}
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}
