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

        // 1. Build the Router from DI container (handles navigation mechanics)
        let router = Container.shared.router()
        self._router = StateObject(wrappedValue: router)

        // 2. Set the initial root screen to splash
        router.setRootView(to: .splash)

        // 3. Configure Global Toast Window Overlay
        ToastWindowManager.shared.configure(alertCoordinator: router.alertCoordinator)

        print("init1")
        print("init2")
    }

    var body: some Scene {
        WindowGroup {
            AppContainerView {
                NavigationControllerContainer(navigationController: router.navigationController)
                    .ignoresSafeArea()
            }
            .environmentObject(router)
            .environmentObject(router.alertCoordinator)
            .environment(\.locale, Locale(identifier: appLanguage))
            .preferredColorScheme(ThemeManager.shared.preferredColorScheme)
            .onOpenURL { url in
                router.handle(url: url)
            }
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
