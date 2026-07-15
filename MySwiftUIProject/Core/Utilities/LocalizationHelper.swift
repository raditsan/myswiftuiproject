//
//  LocalizationHelper.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

// MARK: - Localization

// MySwiftUIProject uses SwiftGen for type-safe localization via the `L10n` enum.
//
// ## Usage
// ```swift
// // Simple string
// Text(L10n.settings)
//
// // String with format arguments
// Text(L10n.xPages(5))
// Text(L10n.deleteDocumentMessage(documentName))
// ```
//
// ## In-app language switching
// The `BundleToken` inside `Generated/Strings+Generated.swift` reads
// `UserDefaults.standard["app_language"]` on every call, so switching
// the stored language value immediately affects all subsequent `L10n.*` lookups
// without requiring an app restart.
//
// ## Adding new strings
// 1. Add the key/value to `en.lproj/Localizable.strings` and `id.lproj/Localizable.strings`
// 2. Run: `swiftgen config run --config swiftgen.yml`
// 3. The new `L10n.xxx` property will be available automatically.

// MARK: - String Extension (SwiftUI convenience)

extension String {
    /// Returns the L10n-aware localized value for a raw key string.
    /// Prefer using `L10n.key` directly for compile-time safety.
    var l10n: String {
        let language = UserDefaults.standard.string(forKey: "app_language") ?? "en"
        guard
            let path = Bundle.main.path(forResource: language, ofType: "lproj"),
            let bundle = Bundle(path: path)
        else {
            return self
        }
        return bundle.localizedString(forKey: self, value: self, table: nil)
    }
}
