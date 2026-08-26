# Claude Project Rules - MySwiftUIProject iOS App

You are working on the **MySwiftUIProject** Swift/SwiftUI codebase. Adhere to these instructions:

## Project Stack & Tools
- **UI Framework**: SwiftUI (iOS 15.0+ deployment target)
- **Language Version**: Swift 5 / 6 (Concurrency safe)
- **Code Linter**: SwiftLint (`.swiftlint.yml`)
- **Code Generator**: SwiftGen (`swiftgen.yml` -> generates `MySwiftUIProject/Generated/Strings+Generated.swift` & `Assets+Generated.swift`)
- **Git Hooks**: pre-commit (`.pre-commit-config.yaml`)

## Directory & Architecture Rules
- Follows **Clean Architecture + MVVM-R**.
- Presentation -> Domain (UseCases, Entities, Repo Protocols) <- Data (Repo Impls, DataSources, DTOs).
- Keep the Domain layer free of SwiftUI/UIKit imports.
- Always map API DTO models to Domain Entities in the Data layer before passing them to the Domain.

## View & ViewModel Conventions
- Views instantiate their ViewModels inline via `@StateObject` and provide a parameterless `init()`:
  ```swift
  public struct FeatureView: View {
      @StateObject private var viewModel = FeatureViewModel()
      @EnvironmentObject var router: AppRouter

      public init() {}
  }
  ```
- ViewModels manage state using `ViewState<T: Equatable>` (`.idle`, `.loading`, `.success(T)`, `.empty`, `.error(String)`):
  ```swift
  @Published public var state: ViewState<[PostEntity]> = .idle
  ```

## Dependency Injection (DI)
- Done via custom `Container` (refer to `Core/DI/`).
- Registrations are separated by concern:
  - `DiContainer.swift`: Core/Network, Router, Analytics & DataSources
  - `DiContainer+Mapper.swift`: Mappers
  - `DiContainer+Repository.swift`: Repositories
  - `DiContainer+UseCase.swift`: Use Cases
- Resolving dependencies: Use `@Injected(\.propertyName)` or `@InjectedObject(\.propertyName)`:
  ```swift
  @Injected(\.fetchPostsUseCase) private var fetchPostsUseCase
  @Injected(\.router) private var router
  @Injected(\.analyticsService) private var analyticsService
  ```
- **IMPORTANT**: **DO NOT** pass dependencies (UseCases, Repositories) into initializer default parameters using `Container.shared`. Initializers of ViewModels and UseCases should remain parameterless.

## Navigation & Modular Routing
We follow a decentralized, type-safe navigation system based on modular routes:
- **Core Navigation Engine**: `AppRouter` is a lightweight wrapper around `UINavigationController` handling push/present/pop transitions.
- **Routes (`Routes/` folder)**:
  Feature routes adopt `AppRouteType` and instantiate their own view (`makeView()` without parameters):
  ```swift
  public enum BookingRoute: AppRouteType {
      case screen1, screen2
      public var destination: AppRouteDestination { return .booking(bookingDestination) }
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
- **Destinations (`Destinations/` folder)**:
  Parameterless targets for pop-back navigation adopting `String, FeatureDestination`:
  ```swift
  public enum BookingDestination: String, FeatureDestination {
      case screen1, screen2
  }
  ```
- **Invoking Navigation**:
  - Push to global route: `router.navigate(to: .settings)`
  - Push to modular feature route: `router.navigate(to: BookingRoute.screen1)`
  - Pop directly back to a specific screen in the stack: `router.popToRoute(.booking(.screen1))`
  - Deep Link Navigation: `router.handle(url: url)`

## Global Toasts & Analytics
- **Toasts**: Triggered via `router.showToast(...)` and rendered dynamically by `ToastContainerView`.
- **Analytics**: Abstracted via `AnalyticsServiceProtocol` with auto screen-view tracking on navigation.

## Localization (Strict Requirement)
- **Do NOT** use `NSLocalizedString` or raw string literals.
- SwiftGen generates dynamic **computed properties** under `L10n` enum.
- Access strings via `L10n.keyName` (e.g., `L10n.settings` or `L10n.xPages(5)`).
- Dynamic in-app language switching is supported via `BundleToken.swift`.

## Developer Workflow Checks & Xcode Build Phases
- **File Naming Conventions (`Check Naming` script)**: Validates suffixes (`UseCase.swift`, `Repository.swift`, `RepositoryImpl.swift`, `Mapper.swift`, `RemoteDataSource.swift`, `Route.swift`, `Destination.swift`, `View.swift`, `ViewModel.swift`).
- **SwiftLint Clean Architecture Enforcements**: Runs on Build Phase (`no_data_layer_in_presentation`, `no_repository_in_presentation`, `no_data_layer_in_domain`, `no_ui_in_domain`, `no_usecase_in_data`).
- Check code formatting: `swiftlint lint --fix --config .swiftlint.yml`
- Feature generator scripts: `./create_feature.sh <FeatureName> <ui|full>`
