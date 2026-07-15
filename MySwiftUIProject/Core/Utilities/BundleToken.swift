//
//  BundleToken.swift
//  MySwiftUIProject
//
//  Created by raditsan on 14/07/26.
//

import Foundation

// MARK: - BundleToken
//
// Custom BundleToken for dynamic in-app language switching.
// Referenced by SwiftGen-generated L10n enum via `BundleToken.bundle`.
//
// SwiftGen is configured (swiftgen.yml) with `bundle: BundleToken.bundle`,
// so it will NOT generate its own BundleToken class — this file owns it.
//
// How it works:
// Every call to `L10n.xxx` ultimately calls `BundleToken.bundle.localizedString(...)`.
// Since `bundle` is a computed var (not a stored property), it resolves the correct
// language bundle fresh on every call — enabling real-time language switching
// without an app restart.

// swiftlint:disable convenience_type
internal final class BundleToken {

    /// Returns the Bundle for the currently selected in-app language.
    /// Reads `app_language` from UserDefaults on every access.
    /// Falls back to the app bundle if the language `.lproj` is not found.
    static var bundle: Bundle {
        let language = UserDefaults.standard.string(forKey: "app_language") ?? "en"
        guard
            let path = Bundle(for: BundleToken.self).path(forResource: language, ofType: "lproj"),
            let languageBundle = Bundle(path: path)
        else {
            return Bundle(for: BundleToken.self)
        }
        return languageBundle
    }

    /// Resolves the localized string dynamically using the current bundle.
    /// Required by SwiftGen's lookupFunction parameter.
    static func localizedString(_ key: String, _ table: String, _ fallback: String) -> String {
        return bundle.localizedString(forKey: key, value: fallback, table: table)
    }

    private init() {}
}
// swiftlint:enable convenience_type
