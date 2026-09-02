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
    case deeplinkFetch(DeeplinkEntryPoint)
    case postDetail(PostEntity)
    case postDetailById(Int)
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
        case .deeplinkFetch:
            return .deeplinkFetch
        case .postDetail:
            return .postDetail
        case .postDetailById:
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
        case .deeplinkFetch(let entryPoint):
            DeeplinkLoaderView(entryPoint: entryPoint)
        case .postDetail(let post):
            PostDetailView(post: post)
        case .postDetailById(let id):
            PostDetailView(postId: id)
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

    // MARK: - Deep Link

    public static var deepLinkHost: String? { nil }

    public static func deepLinkResolve(pathComponents: [String]) -> AppRoute? {
        let host = pathComponents.first ?? ""
        let subComponents = Array(pathComponents.dropFirst())

        switch host {
        case "settings":
            return .settings
        case "home":
            return .home
        case "post":
            if let idString = subComponents.first, let id = Int(idString) {
                return .postDetailById(id)
            }
            return nil
        case "post-preload":
            if let idString = subComponents.first, let id = Int(idString) {
                return .deeplinkFetch(.post(id: id))
            }
            return nil
        default:
            return nil
        }
    }
}
