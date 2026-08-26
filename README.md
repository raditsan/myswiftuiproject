# MySwiftUIProject iOS Project 🏡

MySwiftUIProject is an enterprise-ready, modular iOS application built with SwiftUI, adhering to strict **Clean Architecture + MVVM-R** (Model-View-ViewModel-Router) principles, custom type-safe dependency injection, decentralized type-safe routing, dynamic localization, and decoupled analytics.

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
│   │   ├── Theme/            # App design system tokens (Color, typography, space, radius, shadow)
│   │   └── Utilities/        # ViewState, NetworkMonitor, Analytics, BundleToken, AppLogger
│   ├── Data/                 # Data Layer
│   │   ├── DTO/              # API Data Transfer Objects (Codable models)
│   │   ├── LocalDataSource/  # Database, Cache, or InMemory cache data sources
│   │   ├── Mapper/           # DTO <-> Domain entity translation
│   │   ├── Network/          # APIClient (with Exponential Backoff Retry), Endpoints, RequestBuilder
│   │   └── Repository/       # Repository implementations (PostRepositoryImpl, etc.)
│   ├── Domain/               # Domain Layer (Pure Swift, No SwiftUI/UIKit dependencies)
│   │   ├── Entity/           # Business data structures (PostEntity, etc.)
│   │   ├── Error/            # Domain & Repository business errors
│   │   ├── Repository/       # Repository protocols (interfaces)
│   │   └── UseCase/          # Application business logic (Interactors)
│   ├── Presentation/         # Presentation Layer (SwiftUI)
│   │   ├── Feature/          # App features grouped by module (Home, Settings, Detail, Splash, etc.)
│   │   │   └── View/ViewModel files
│   │   └── Shared/           # Shared views, Navigation (Routes, Destinations, AppRouter), Components
│   │       ├── Components/   # Reusable UI widgets (AppContainerView, RemoteImage, ToastOverlayView, etc.)
│   │       └── Navigation/   # AppRouter, DeepLinkHandler, AlertCoordinator, Routes, Destinations
│   ├── Generated/            # SwiftGen-generated files (DO NOT EDIT MANUALLY)
│   │   ├── Strings+Generated.swift
│   │   └── Assets+Generated.swift
│   ├── en.lproj/ & id.lproj/ # Localization string catalogs
│   └── MySwiftUIProjectApp.swift      # Entry point
└── Scripts/                  # SwiftLint, SwiftGen, and Feature automation scripts
```

---

## 🏛️ Clean Architecture + MVVM-R

We follow a strict unidirectional dependency rule:
- **Presentation Layer** talks to **Domain (Use Cases)** and **AppRouter**.
- **Domain Layer** defines business logic and **Repository Protocols** (Pure Swift, no UI imports).
- **Data Layer** implements **Repository Protocols** and talks to external APIs or local caches.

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
4. **UI State Pattern**: Use the standard generic `ViewState<T: Equatable>` enum (`.idle`, `.loading`, `.success(T)`, `.empty`, `.error(String)`):
   ```swift
   @Published public var state: ViewState<[PostEntity]> = .idle
   ```

---

## 💉 Dependency Injection (DI)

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
- **Syntax Support**: You can also resolve dependencies directly via call syntax: `Container.shared.router()`.
- **IMPORTANT**: **DO NOT** pass dependencies (UseCases, Repositories) into initializer default parameters using `Container.shared`. Initializers of ViewModels and UseCases should remain parameterless where possible.

---

## 🧭 Navigation & Modular Routing

We follow a decentralized, type-safe navigation system based on modular routes:

### 🔑 Core Principles:
1. **Core Navigation Engine**: `AppRouter` is a lightweight wrapper around `UINavigationController` handling push/present/pop transitions.
2. **Declaration over Imperative**: Routes per feature are isolated into separate files and declared declaratively by adopting `AppRouteType`.
3. **File Structure Organization**:
   - Routes: `MySwiftUIProject/Presentation/Shared/Navigation/Routes/` (one route per file).
   - Destinations: `MySwiftUIProject/Presentation/Shared/Navigation/Destinations/` (one destination per file).

### 🛠️ Usage & Implementation:

- **Defining a Route**:
  Create a route enum adopting `AppRouteType` (which is automatically `Hashable`). This route maps its destination (`destination`) and instantiates its own view (`makeView()`):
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
  Create a custom destination enum adopting `String` and `FeatureDestination` (composition of `CaseIterable, Sendable, Hashable`):
  ```swift
  public enum BookingDestination: String, FeatureDestination {
      case screen1, screen2
  }
  ```
  Register the destination into the central `AppRouteDestination` enum in `AppRouteDestination.swift`.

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

## 🔔 Global Toasts & App Container

- **Root Overlay**: Wrapped globally via `AppContainerView` around the root navigation controller.
- **Triggering Toasts**:
  ```swift
  router.showToast(title: "Success", message: "Item updated successfully", style: .success)
  ```
- **Custom Durations & Styles**: Supports `.info`, `.success`, `.warning`, and `.error` with customizable presentation durations and interactive dismiss gestures.

---

## 📊 Analytics & Logger Abstraction

- **Decoupled Architecture**: Event tracking is fully abstracted via `AnalyticsServiceProtocol` & `AnalyticsEvent`, keeping Presentation and Domain layers 100% independent of specific 3rd-party SDKs (Firebase, Mixpanel, Amplitude).
- **Composite Providers**: `AnalyticsService` broadcasts events to multiple registered providers simultaneously (e.g. `ConsoleAnalyticsProvider` for debug, production provider stubs for release).
- **Automatic Screen View Tracking**: `AppRouter` automatically records screen view events upon every navigation transition.
- **Event Tracking Usage**:
  ```swift
  analyticsService.track(event: AnalyticsEvent(name: "item_purchased", parameters: ["item_id": "123"]))
  ```

---

## 🌐 Localization & String Assets

**DO NOT use raw string literals, `NSLocalizedString`, or the old `LocalizedString` function.**

- **Static Strings**: Always use SwiftGen-generated **computed properties** under `L10n`:
  ```swift
  Text(L10n.settings) // Compiles to computed static var
  ```
- **Strings with Arguments**: Use SwiftGen generated functions:
  ```swift
  Text(L10n.xPages(5)) // String format with %d
  ```
- **In-App Dynamic Language Switching**: Resolves automatically. `BundleToken.swift` intercepts all lookups and queries `UserDefaults.standard.string(forKey: "app_language")` dynamically.

---

## 🛠️ Tooling & Quality Rules

### 1. SwiftLint & Clean Architecture Enforcements (Xcode Build Phase)
SwiftLint configuration is located inside `.swiftlint.yml`.
Custom rules strictly enforce architecture boundaries at compile-time:
- `no_data_layer_in_presentation`: Presentation layer cannot access Data layer classes.
- `no_repository_in_presentation`: Presentation layer must only access Use Cases, never Repositories directly.
- `no_data_layer_in_domain`: Domain layer must not access Data layer classes.
- `no_ui_in_domain`: Domain layer must not import `SwiftUI` or `UIKit`.
- `no_usecase_in_data`: Data layer must not access Use Cases.

To run manually:
```bash
brew install swiftlint
swiftlint lint --fix --config .swiftlint.yml
```

### 2. Xcode Build Phase File Naming Enforcements (`Check Naming` Script)
Suffix patterns for file names are strictly verified on compile-time:
- `Domain/UseCase/` -> `UseCase.swift`
- `Domain/Repository/` -> `Repository.swift`
- `Data/Repository/` -> `RepositoryImpl.swift`
- `Data/Mapper/` -> `Mapper.swift`
- `Data/RemoteDataSource/` and `Data/LocalDataSource/` -> `RemoteDataSource.swift` / `LocalDataSource.swift`
- `Presentation/Shared/Navigation/Routes/` -> `Route.swift`
- `Presentation/Shared/Navigation/Destinations/` -> `Destination.swift`
- `Presentation/Feature/` -> `View.swift`, `Views.swift`, or `ViewModel.swift`

### 3. SwiftGen
Runs automatically on Build Phase. If strings or assets are added/modified, the L10n computed properties are updated automatically.
To run manually:
```bash
brew install swiftgen
swiftgen config run --config swiftgen.yml
```

### 4. Pre-commit Hooks
Pre-commit hooks check code format and trailing whitespaces. 
To install and run:
```bash
brew install pre-commit
pre-commit install
pre-commit run --all-files
```

---

## 🧪 Running Tests

### Unit & UI Tests
To run unit and UI tests on a concrete iOS Simulator:
```bash
# Automated Test Runner
./run_tests.sh
```

```bash
# Verify available simulators
xcrun simctl list devices

# Run tests
xcodebuild -project MySwiftUIProject.xcodeproj \
  -scheme MySwiftUIProject \
  -destination "platform=iOS Simulator,name=iPhone 17" \
  test
```

---

## 🚀 Bootstrapping a New Project

If you are using this codebase as a boilerplate template for a new application, you can easily rename the Xcode Project, Target name, App Display name, and Bundle Identifier with a single command using the custom python-based configuration script:

```bash
# Make sure you are in the project root directory
chmod +x configure.sh

# Run the interactive script
./configure.sh
```

Alternatively, you can pass arguments directly to run in non-interactive mode:
```bash
./configure.sh [NewProjectName] "[NewAppName]" [NewBundleIdentifier]

# Example:
./configure.sh FinanceApp "Finance Tracker" com.mycompany.finance
```

The script will automatically:
1. Rename all physical directories (`MySwiftUIProject`, `MySwiftUIProjectTests`, `MySwiftUIProjectUITests`, and `MySwiftUIProject.xcodeproj`).
2. Update references in `project.pbxproj` and `.xcscheme` files.
3. Replace the `APP_NAME` configuration in `.xcconfig` environments.
4. Replace the main `PRODUCT_BUNDLE_IDENTIFIER` and automatically append `.Tests`/`.UITests` suffixes for test schemes.
5. Clean temporary Xcode cache files.

---

## 🛠️ Automated Feature Management

We provide custom automation scripts to easily create or delete features following our strict **Clean Architecture + MVVM-R** structure and file naming conventions.

### 1. Generating a Feature (`create_feature.sh`)

This script generates all boilerplate files and automatically registers them in the central router and dependency injection container.

#### Run Interactively:
```bash
./create_feature.sh
```

#### Run Non-Interactively (Quick Command):
- **UI & Navigation Only (MVVM-R)**:
  ```bash
  ./create_feature.sh <FeatureName> ui
  ```
- **Full Clean Architecture (UI + Domain + Data)**:
  ```bash
  ./create_feature.sh <FeatureName> full
  ```

#### Sub-Features & Feature Grouping:
To organize sub-features inside parent directories (e.g. `BookingDetailReceipt` inside `BookingDetail`), use a path-based format with a `/` separator:
```bash
./create_feature.sh BookingDetail/BookingDetailReceipt full
```

---

### 2. Deleting a Feature (`remove_feature.sh`)

This script deletes all generated files of a feature, cleans up empty directories, and completely reverts registrations in router and DI files.

#### Usage:
```bash
./remove_feature.sh <FeatureName>
# Or for sub-features:
./remove_feature.sh BookingDetail/BookingDetailReceipt
```

---

### 3. Cleaning Unused Localization Keys (`remove_unused_strings.sh`)

This script automatically scans all Swift files in the project to find unused localization keys in `Localizable.strings` files, prompts for confirmation, deletes them safely, and automatically triggers SwiftGen to rebuild the type-safe `L10n` references.

```bash
./remove_unused_strings.sh
```

---

### 4. Cleaning Unused Assets (`remove_unused_assets.sh`)

This script automatically scans all Swift source files to find unused image and color assets in `Assets.xcassets`. It matches SwiftGen-generated asset references, prompts for confirmation, deletes the unused folders, and regenerates the SwiftGen asset mappings.

```bash
./remove_unused_assets.sh
```

---

### 5. Dependency Injection Integrity Checker (`check_di_integrity.sh`)

This script validates your custom Factory Dependency Injection container. It checks for:
- **Missing DI Registrations**: Detects any UseCase implementation class, Repository implementation class, or Mapper class defined in source code but not registered in its respective `DiContainer+*.swift` file.
- **Unused DI Factories**: Identifies registered Factory properties that are never injected via `@Injected(\.propertyName)` anywhere in the application.

```bash
./check_di_integrity.sh
```

---

### 6. Automatic Test Mocks Generator (`generate_mocks.sh`)

This script scans all Swift protocols defined inside `Domain/Repository/` and `Domain/UseCase/` folders, parses their functions and properties, and automatically generates robust, compiler-safe mock classes prefixed with `AutoMock` (e.g. `AutoMockPostRepository` for `PostRepository`) inside the `MySwiftUIProjectTests/Mocks/` folder.

```bash
./generate_mocks.sh
```

---

### 7. Clean Architecture Boundary Checker (`check_architecture_rules.sh`)

A lightweight architectural validator that scans source files in `Domain/`, `Presentation/`, and `Data/` folders to enforce strict Clean Architecture dependency boundaries:
- **Domain**: Cannot import `UIKit`/`SwiftUI` or reference `Data` layer classes.
- **Presentation**: Cannot import/reference `Data` layer implementations directly (must go through UseCase protocols).
- **Data**: Cannot import/reference `UseCase` classes directly (must remain independent of higher layers).

```bash
./check_architecture_rules.sh
```

---

### 8. API Endpoint Boilerplate Generator (`create_api_endpoint.sh`)

Automatically scaffolds network boilerplate when integrating new remote REST API requests:
1. Generates the Domain Entity placeholder.
2. Generates the `Codable, Sendable` response DTO.
3. Generates the Mapper class and registers it in `DiContainer+Mapper.swift`.
4. Creates or updates the `*Endpoint.swift` APIEndpoint configuration enum with the new request case.

```bash
./create_api_endpoint.sh <GroupName> <EndpointName> <HTTPMethod> <APIPath>

# Example:
./create_api_endpoint.sh Product getProductDetails GET products/{id}
```

---

### 9. UseCase Boilerplate Generator (`create_usecase.sh`)

Automatically generates a new UseCase (protocol + implementation) for a specific feature, complete with automatic Dependency Injection container registration.

```bash
./create_usecase.sh <FeatureName> <UseCaseName>

# Example:
./create_usecase.sh Post GetPopularPosts
```
