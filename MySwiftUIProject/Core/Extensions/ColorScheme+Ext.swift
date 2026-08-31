//
//  ColorScheme+Ext.swift
//  MySwiftUIProject
//
//  Created by raditsan on 31/08/26.
//

import SwiftUI

public extension ColorScheme {
    var toUIUserInterfaceStyle: UIUserInterfaceStyle {
        switch self {
        case .dark:
            return .dark
        case .light:
            return .light
        @unknown default:
            return .light
        }
    }
}
