//
//  AppRoute.swift
//  MySwiftUIProject
//
//  Created by raditsan on 14/07/26.
//

import SwiftUI

// MARK: - Global App Route Enum
public enum AppRoute: AppRouteType {
    case settings
    case postDetail(PostEntity)
    case demo(PopBackDemoRoute)
    case booking(BookingRoute)
    case payment(PaymentRoute)
    case profile(ProfileRoute)
    case search(SearchRoute)
    case support(SupportRoute)

    public var destination: AppRouteDestination {
        switch self {
        case .settings:
            return .settings
        case .postDetail:
            return .postDetail
        case .demo(let subRoute):
            return .demo(subRoute.demoDestination)
        case .booking(let subRoute):
            return .booking(subRoute.bookingDestination)
        case .payment(let subRoute):
            return .payment(subRoute.paymentDestination)
        case .profile(let subRoute):
            return .profile(subRoute.profileDestination)
        case .search(let subRoute):
            return .search(subRoute.searchDestination)
        case .support(let subRoute):
            return .support(subRoute.supportDestination)
        }
    }

    @MainActor @ViewBuilder
    public func makeView(factory: AppViewFactory) -> some View {
        switch self {
        case .settings:
            factory.makeSettingsView()
        case .postDetail(let post):
            factory.makePostDetailView(post: post)
        case .demo(let subRoute):
            subRoute.makeView(factory: factory)
        case .booking(let subRoute):
            subRoute.makeView(factory: factory)
        case .payment(let subRoute):
            subRoute.makeView(factory: factory)
        case .profile(let subRoute):
            subRoute.makeView(factory: factory)
        case .search(let subRoute):
            subRoute.makeView(factory: factory)
        case .support(let subRoute):
            subRoute.makeView(factory: factory)
        }
    }
}
