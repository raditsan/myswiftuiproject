//
//  ProfileRoute.swift
//  MySwiftUIProject
//
//  Created by raditsan on 14/07/26.
//

import SwiftUI

public enum ProfileRoute: AppRouteType {
    case screen1
    case screen2
    case screen3
    case screen4
    case screen5

    public var destination: AppRouteDestination {
        return .profile(profileDestination)
    }

    public var profileDestination: ProfileDestination {
        switch self {
        case .screen1: return .screen1
        case .screen2: return .screen2
        case .screen3: return .screen3
        case .screen4: return .screen4
        case .screen5: return .screen5
        }
    }

    @MainActor @ViewBuilder
    public func makeView(factory: AppViewFactory) -> some View {
        switch self {
        case .screen1:
            ProfileScreen1()
        case .screen2:
            ProfileScreen2()
        case .screen3:
            ProfileScreen3()
        case .screen4:
            ProfileScreen4()
        case .screen5:
            ProfileScreen5()
        }
    }
}
