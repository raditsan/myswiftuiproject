//
//  MySwiftUIProjectApp.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import SwiftUI
#if DEBUG
import DebugSwift
#endif

@MainActor
struct MySwiftUIProjectApp: App {
    @StateObject private var router: AppRouter

    @AppStorage("app_language") var appLanguage: String = "en"
    @AppStorage("app_theme") var appTheme: String = "system"

    #if DEBUG
    private let debugSwift = DebugSwift()
    #endif

    init() {
        #if DEBUG
        debugSwift.setup()
        debugSwift.show()
        #endif

        AppLogger.shared.info("Application starting up...", category: .general)

        // 1. Build the ViewFactory (knows how to create Views + ViewModels)
        let factory = AppViewFactory()

        // 2. Build the Router with the factory injected (knows only navigation mechanics)
        let router = AppRouter(viewFactory: factory)
        self._router = StateObject(wrappedValue: router)

        // 3. Set the root screen via factory — no manual ViewModel creation here
        router.setRootView(factory.makeHomeView())
    }

    var body: some Scene {
        WindowGroup {
            NavigationControllerContainer(navigationController: router.navigationController)
                .ignoresSafeArea()
                .environmentObject(router)
                .environment(\.locale, Locale(identifier: appLanguage))
                .preferredColorScheme(ThemeManager.shared.preferredColorScheme)
                .onShake {
                    #if DEBUG
                    debugSwift.toggle()
                    #endif
                }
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
