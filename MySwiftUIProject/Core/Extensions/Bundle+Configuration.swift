//
//  Bundle+Configuration.swift
//  MySwiftUIProject
//
//  Created by raditsan on 15/07/26.
//

import Foundation

extension Bundle {
    /// Dynamically resolves the API Base URL configured in the .xcconfig targets.
    public var apiBaseURL: URL {
        guard let urlString = infoDictionary?["API_BASE_URL"] as? String else {
            fatalError("API_BASE_URL key is missing from Info.plist")
        }
        
        // Clean any accidental spaces or wrapping quotes from plist reading
        let cleaned = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard let url = URL(string: cleaned) else {
            fatalError("API_BASE_URL '\(cleaned)' is not a valid URL")
        }
        return url
    }
    
    /// Dynamically resolves the App Version (e.g., "1.0.0") configured via MARKETING_VERSION.
    public var appVersion: String {
        infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }
    
    /// Dynamically resolves the Build Number (e.g., "1") configured via CURRENT_PROJECT_VERSION.
    public var buildNumber: String {
        infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }
    
    /// Helper to get a formatted version string (e.g., "Version 1.0.0 (1)").
    public var formattedVersion: String {
        "Version \(appVersion) (\(buildNumber))"
    }
}
