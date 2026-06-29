//
//  LocalizationHelper.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

/// Fetches localized string dynamically based on the "app_language" stored in UserDefaults.
/// This allows real-time in-app language switching on iOS 15.
public func LocalizedString(_ key: String, comment: String = "") -> String {
    let language = UserDefaults.standard.string(forKey: "app_language") ?? "en"
    guard let path = Bundle.main.path(forResource: language, ofType: "lproj"),
          let bundle = Bundle(path: path) else {
        return NSLocalizedString(key, comment: comment)
    }
    return bundle.localizedString(forKey: key, value: nil, table: nil)
}
