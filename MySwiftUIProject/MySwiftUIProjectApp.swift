//
//  MySwiftUIProjectApp.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import SwiftUI

@MainActor
struct MySwiftUIProjectApp: App {
    @StateObject private var router = AppRouter()
    @StateObject private var homeViewModel: HomeViewModel
    
    @AppStorage("app_language") var appLanguage: String = "en"
    @AppStorage("app_theme") var appTheme: String = "system"
    
    init() {
        // Log application startup
        AppLogger.shared.info("Application starting up...", category: .general)

        let routerInstance = AppRouter()
        self._router = StateObject(wrappedValue: routerInstance)
        
        let homeVM = HomeViewModel()
        self._homeViewModel = StateObject(wrappedValue: homeVM)
        
        let homeView = HomeView(viewModel: homeVM)
        routerInstance.setRootView(homeView)
    }
    
    var body: some Scene {
        WindowGroup {
            NavigationControllerContainer(navigationController: router.navigationController)
                .ignoresSafeArea()
                .environmentObject(router)
                .environment(\.locale, Locale(identifier: appLanguage))
                .preferredColorScheme(ThemeManager.shared.preferredColorScheme)
        }
    }
}

@MainActor
struct TestApp: App {
    var body: some Scene {
        WindowGroup {
            Text("Running Unit Tests...")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.black)
                .foregroundColor(.white)
        }
    }
}

@main
struct AppLauncher {
    static func main() {
        if NSClassFromString("XCTestCase") != nil {
            TestApp.main()
        } else {
            MySwiftUIProjectApp.main()
        }
    }
}
