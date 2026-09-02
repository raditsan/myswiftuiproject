# MySwiftUIProject iOS Project Rules & Architecture Guidance

Welcome AI Assistant! This file defines the architecture, project structure, coding standards, and tooling constraints for **MySwiftUIProject**. Please read and adhere to these guidelines closely.

---

## 📂 Project Directory Structure

```
MySwiftUIProjectIos/
├── MySwiftUIProject/
│   ├── Configs/              # Build configs (.xcconfig)
│   ├── Core/                 # Shared foundation modules
│   │   ├── DI/               # Lightweight Dependency Injection (Factory pattern)
│   │   ├── Extensions/       # Swift/SwiftUI extension utilities (Color, View, etc.)
│   │   ├── Logging/          # Logging utilities
│   │   ├── Theme/            # App design system tokens (Color, typography, space, radius)
│   │   └── Utilities/        # ViewState, NetworkMonitor, Analytics, BundleToken, AppLogger
│   ├── Data/                 # Data Layer
│   │   ├── DTO/              # API Data Transfer Objects (Codable models)
│   │   ├── LocalDataSource/  # Database, Cache, or InMemory cache data sources
│   │   ├── Mapper/           # DTO <-> Domain entity translation
│   │   ├── Network/          # APIClient (Retry logic), Endpoint definitions, RequestBuilder
│   │   └── Repository/       # Repository implementations (PostRepositoryImpl, etc.)
│   ├── Domain/               # Domain Layer (Pure Swift, No SwiftUI/UIKit dependencies)
│   │   ├── Entity/           # Business data structures (PostEntity, etc.)
│   │   ├── Repository/       # Repository protocols (interfaces)
│   │   └── UseCase/          # Application business logic (Interactors)
│   ├── Presentation/         # Presentation Layer (SwiftUI)
│   │   ├── Feature/          # App features grouped by module (Home, Settings, Detail, Splash)
│   │   │   └── View/ViewModel files
│   │   └── Shared/           # Shared views, Navigation (Routes, Destinations, AppRouter), Components
│   │       ├── Components/   # Reusable UI widgets (ToastContainerView, RemoteImage, etc.)
│   │       └── Navigation/   # AppRouter, DeepLinkHandler, AlertCoordinator, Routes, Destinations
│   ├── Generated/            # SwiftGen-generated files (DO NOT EDIT MANUALLY)
│   │   ├── Strings+Generated.swift
│   │   └── Assets+Generated.swift
│   ├── en.lproj/ & id.lproj/ # Localization string catalogs
│   └── MySwiftUIProjectApp.swift      # Entry point
└── Scripts/                  # SwiftLint, SwiftGen, and Feature automation scripts
```

---

## 🏛️ Architecture: Clean Architecture + MVVM-R

We follow a strict unidirectional dependency rule:
- **Presentation** talks to **Domain (Use Cases)** and **Router**.
- **Domain** defines business logic and **Repository Protocols** (Pure Swift, no UI imports).
- **Data** implements **Repository Protocols** and talks to external APIs or local caches.

### 🔑 Key Guidelines:
1. **No SwiftUI/UIKit in Domain**: Keep Domain pure Swift.
2. **View & ViewModel Lifecycle**:
   - Views instantiate their ViewModels inline via `@StateObject` and provide a parameterless `init()`:
     ```swift
     public struct FeatureView: View {
         @StateObject private var viewModel = FeatureViewModel()
         @EnvironmentObject var router: AppRouter

         public init() {}
     }
     ```
   - ViewModels resolve dependencies exclusively via `@Injected(\.key)` property wrappers.
3. **Mappers**: Always map DTOs to Domain Entities inside the Data layer. Do not leak DTOs to Domain/Presentation.
4. **UI State Pattern**: Use the standard `ViewState<T: Equatable>` enum (`.idle`, `.loading`, `.success(T)`, `.empty`, `.error(String)`):
   ```swift
   @Published public var state: ViewState<[PostEntity]> = .idle
   ```

---

## 💉 Dependency Injection (DI) Pattern

We use a custom, lightweight DI container mirroring the *Factory* library.

- **Registration** is split into separate extensions in `MySwiftUIProject/Core/DI/`:
  - `DiContainer.swift` – Core/Network, Router, Analytics, & Data Sources
  - `DiContainer+Mapper.swift` – Mappers
  - `DiContainer+Repository.swift` – Repositories
  - `DiContainer+UseCase.swift` – Use Cases
- **Usage & Resolution**: Dependencies must be resolved **only** via `@Injected(\.key)` or `@InjectedObject(\.key)` property wrappers:
  ```swift
  @Injected(\.fetchPostsUseCase) private var fetchPostsUseCase
  @Injected(\.router) private var router
  @Injected(\.analyticsService) private var analyticsService
  ```
- **IMPORTANT**: **DO NOT** pass dependencies (UseCases, Repositories) into initializer/constructor default parameters using `Container.shared`. Initializers of ViewModels and UseCases should remain parameterless where possible.

---

## 🧭 Navigation & Modular Routing

We follow a decentralized, type-safe navigation system based on modular routes:

### 🔑 Core Principles:
1. **Core Navigation Engine**: `AppRouter` is a lightweight wrapper around `UINavigationController` handling push/present/pop transitions.
2. **Declaration over Imperative**: Routes per feature are isolated into separate files and declared declaratively by adopting `AppRouteType`.
3. **File Structure Organization**:
   - Routes: [`MySwiftUIProject/Presentation/Shared/Navigation/Routes/`](MySwiftUIProject/Presentation/Shared/Navigation/Routes/) (one route per file).
   - Destinations: [`MySwiftUIProject/Presentation/Shared/Navigation/Destinations/`](MySwiftUIProject/Presentation/Shared/Navigation/Destinations/) (one destination per file).

### 🛠️ Usage & Implementation:

- **Defining a Route**:
  Create a route enum that adopts `AppRouteType` (which is automatically `Hashable`). This route maps its destination (`destination`) and instantiates its own view (`makeView`):
  ```swift
  public enum BookingRoute: AppRouteType {
      case screen1, screen2
      
      public var destination: AppRouteDestination {
          return .booking(bookingDestination)
      }
      
      public var bookingDestination: BookingDestination {
          switch self {
          case .screen1: return .screen1
          case .screen2: return .screen2
          }
      }
      
      @MainActor @ViewBuilder
      public func makeView() -> some View {
          switch self {
          case .screen1: BookingScreen1View()
          case .screen2: BookingScreen2View()
          }
      }
  }
  ```

- **Defining a Destination**:
  Create a custom destination enum that adopts `String` and `FeatureDestination` (composition of `CaseIterable, Sendable, Hashable`):
  ```swift
  public enum BookingDestination: String, FeatureDestination {
      case screen1, screen2
  }
  ```
  Register the destination into the central `AppRouteDestination` enum in [`AppRouteDestination.swift`](MySwiftUIProject/Presentation/Shared/Navigation/AppRouteDestination.swift).

- **Invoking Navigation**:
  ```swift
  // Push to a global route
  router.navigate(to: .settings)
  
  // Push to a modular feature route
  router.navigate(to: BookingRoute.screen1)
  
  // Normal pop
  router.pop()
  
  // Pop directly back to a specific screen in the stack (pop back)
  router.popToRoute(.booking(.screen1))
  
  // Deep Link Handling
  router.handle(url: url)
  ```

---

## 🔔 Global Toasts & Analytics

- **Toast Notifications**: Triggered via `router.showToast(...)` or `alertCoordinator.showToast(...)` and automatically rendered by `ToastContainerView` at the app root level:
  ```swift
  router.showToast(title: "Success", message: "Item added successfully", style: .success)
  ```
- **Analytics Engine**: Abstracted via `AnalyticsServiceProtocol` with auto screen-view tracking on navigation and domain event tracking:
  ```swift
  analyticsService.track(event: AnalyticsEvent(name: "item_purchased", parameters: ["id": item.id]))
  ```

---

## 🌐 Localization & String Assets (Crucial)

**DO NOT use raw string literals, `NSLocalizedString`, or the old `LocalizedString` function.**

- **Static Strings**: Always use SwiftGen-generated **computed properties** under `L10n`:
  ```swift
  Text(L10n.settings) // Compiles to computed static var
  ```
- **Strings with Arguments**: Use SwiftGen generated functions:
  ```swift
  Text(L10n.xPages(5)) // String format with %d
  ```
- **In-App Dynamic Language Switching**: Resolves automatically. `BundleToken.swift` dynamically intercepts all lookups and queries `UserDefaults.standard.string(forKey: "app_language")`.

---

## 🛠️ Tooling & Quality Rules

1. **SwiftLint & Clean Architecture Enforcements**:
   - Configuration is inside `.swiftlint.yml`.
   - Never use raw print statements, use `AppLogger.shared`.
   - Custom rules in SwiftLint strictly enforce architecture boundaries:
     - `no_data_layer_in_presentation`: Presentation layer cannot access Data layer classes.
     - `no_repository_in_presentation`: Presentation layer must only access Use Cases, never Repositories directly.
     - `no_data_layer_in_domain`: Domain layer must not access Data layer classes.
     - `no_ui_in_domain`: Domain layer must not import `SwiftUI` or `UIKit`.
     - `no_usecase_in_data`: Data layer must not access Use Cases.
   - Clean up style warnings using `/opt/homebrew/bin/swiftlint lint --fix --config .swiftlint.yml`.
2. **Xcode Build Phase File Naming Enforcements (`Check Naming` Script)**:
   - Suffix patterns for file names are strictly verified on compile-time:
     - `Domain/UseCase/` -> `UseCase.swift`
     - `Domain/Repository/` -> `Repository.swift`
     - `Data/Repository/` -> `RepositoryImpl.swift`
     - `Data/Mapper/` -> `Mapper.swift`
     - `Data/RemoteDataSource/` and `Data/LocalDataSource/` -> `RemoteDataSource.swift` / `LocalDataSource.swift`
     - `Presentation/Shared/Navigation/Routes/` -> `Route.swift`
     - `Presentation/Shared/Navigation/Destinations/` -> `Destination.swift`
     - `Presentation/Feature/` -> `View.swift`, `Views.swift`, `ViewModel.swift`, `Flow.swift`, or `Factory.swift`
3. **SwiftGen**:
   - Configured in `swiftgen.yml`. Runs automatically on Build Phase.
4. **Feature Automation Scripts**:
   - Create new feature: `./create_feature.sh <FeatureName> <ui|full>`
   - Delete/deregister feature: `python3 Scripts/remove_feature.py <FeatureName>`
