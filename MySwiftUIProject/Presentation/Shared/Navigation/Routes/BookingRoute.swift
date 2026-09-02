//
//  BookingRoute.swift
//  MySwiftUIProject
//
//  Created by raditsan on 14/07/26.
//

import SwiftUI

public enum BookingRoute: AppRouteType {
    case screen1
    case screen2
    case screen3
    case screen4
    case screen5

    public var destination: AppRouteDestination {
        return .booking(bookingDestination)
    }

    public var bookingDestination: BookingDestination {
        switch self {
        case .screen1: return .screen1
        case .screen2: return .screen2
        case .screen3: return .screen3
        case .screen4: return .screen4
        case .screen5: return .screen5
        }
    }

    @MainActor @ViewBuilder
    public func makeView() -> some View {
        switch self {
        case .screen1:
            BookingScreen1()
        case .screen2:
            BookingScreen2()
        case .screen3:
            BookingScreen3()
        case .screen4:
            BookingScreen4()
        case .screen5:
            BookingScreen5()
        }
    }

    public static var deepLinkHost: String? { "booking" }

    public static func deepLinkResolve(pathComponents: [String]) -> AppRoute? {
        guard pathComponents.first == deepLinkHost else { return nil }
        let subPath = pathComponents.dropFirst().first

        switch subPath {
        case "screen2": return .booking(.screen2)
        case "screen3": return .booking(.screen3)
        case "screen4": return .booking(.screen4)
        case "screen5": return .booking(.screen5)
        default:        return .booking(.screen1)
        }
    }
}
