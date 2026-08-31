//
//  AppRoute.swift
//  MySwiftUIProject
//
//  Created by raditsan on 14/07/26.
//

import SwiftUI

// MARK: - Global App Route Enum
public enum AppRoute: AppRouteType {
    case splash
    case home
    case settings
    case postDetail(PostEntity)
    case demo(PopBackDemoRoute)
    case booking(BookingRoute)
    case payment(PaymentRoute)
    case profile(ProfileRoute)
    case search(SearchRoute)
    case support(SupportRoute)
    case sheet(BottomSheetRoute)

    public var destination: AppRouteDestination {
        switch self {
        case .splash:
            return .splash
        case .home:
            return .home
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
        case .sheet(let subRoute):
            return .bottomSheet(subRoute.sheetDestination)
        }
    }

    @MainActor @ViewBuilder
    public func makeView() -> some View {
        switch self {
        case .splash:
            SplashView()
        case .home:
            HomeView()
        case .settings:
            SettingsView()
        case .postDetail(let post):
            PostDetailView(viewModel: PostDetailViewModel(post: post))
        case .demo(let subRoute):
            subRoute.makeView()
        case .booking(let subRoute):
            subRoute.makeView()
        case .payment(let subRoute):
            subRoute.makeView()
        case .profile(let subRoute):
            subRoute.makeView()
        case .search(let subRoute):
            subRoute.makeView()
        case .support(let subRoute):
            subRoute.makeView()
        case .sheet(let subRoute):
            subRoute.makeView()
        }
    }

    public var sheetConfiguration: SheetConfiguration? {
        switch self {
        case .sheet(let subRoute):
            return subRoute.sheetConfiguration
        default:
            return nil
        }
    }
}
