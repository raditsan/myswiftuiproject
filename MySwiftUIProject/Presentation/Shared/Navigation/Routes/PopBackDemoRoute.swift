//
//  PopBackDemoRoute.swift
//  MySwiftUIProject
//
//  Created by raditsan on 14/07/26.
//

import SwiftUI

// MARK: - Pop Back Demo Route Enum
public enum PopBackDemoRoute: AppRouteType {
    case screenA
    case screenB
    case screenC
    case screenD

    public var destination: AppRouteDestination {
        return .demo(demoDestination)
    }

    public var demoDestination: PopBackDemoDestination {
        switch self {
        case .screenA: return .screenA
        case .screenB: return .screenB
        case .screenC: return .screenC
        case .screenD: return .screenD
        }
    }

    @MainActor @ViewBuilder
    public func makeView(factory: AppViewFactory) -> some View {
        switch self {
        case .screenA:
            factory.makeScreenA()
        case .screenB:
            factory.makeScreenB()
        case .screenC:
            factory.makeScreenC()
        case .screenD:
            factory.makeScreenD()
        }
    }
}
