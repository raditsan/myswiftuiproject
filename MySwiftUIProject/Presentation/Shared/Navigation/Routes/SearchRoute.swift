//
//  SearchRoute.swift
//  MySwiftUIProject
//
//  Created by raditsan on 14/07/26.
//

import SwiftUI

public enum SearchRoute: AppRouteType {
    case screen1
    case screen2
    case screen3
    case screen4
    case screen5

    public var destination: AppRouteDestination {
        return .search(searchDestination)
    }

    public var searchDestination: SearchDestination {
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
            SearchScreen1()
        case .screen2:
            SearchScreen2()
        case .screen3:
            SearchScreen3()
        case .screen4:
            SearchScreen4()
        case .screen5:
            SearchScreen5()
        }
    }
}
