//
//  SupportRoute.swift
//  MySwiftUIProject
//
//  Created by raditsan on 14/07/26.
//

import SwiftUI

public enum SupportRoute: AppRouteType {
    case screen1
    case screen2
    case screen3
    case screen4
    case screen5

    public var destination: AppRouteDestination {
        return .support(supportDestination)
    }

    public var supportDestination: SupportDestination {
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
            SupportScreen1()
        case .screen2:
            SupportScreen2()
        case .screen3:
            SupportScreen3()
        case .screen4:
            SupportScreen4()
        case .screen5:
            SupportScreen5()
        }
    }
}
