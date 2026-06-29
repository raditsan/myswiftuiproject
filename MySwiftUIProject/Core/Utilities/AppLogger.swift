//
//  AppLogger.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation
import os.log

public enum LogCategory: String {
    case general = "General"
    case network = "Network"
    case database = "Database"
    case ui = "UI"
}

public final class AppLogger: Sendable {
    public static let shared = AppLogger()
    
    private init() {}
    
    public func info(_ message: String, category: LogCategory = .general) {
        log(message, level: .info, category: category)
    }
    
    public func debug(_ message: String, category: LogCategory = .general) {
        log(message, level: .debug, category: category)
    }
    
    public func warning(_ message: String, category: LogCategory = .general) {
        log(message, level: .warning, category: category)
    }
    
    public func error(_ message: String, category: LogCategory = .general) {
        log(message, level: .error, category: category)
    }
    
    private func log(_ message: String, level: LogLevel, category: LogCategory) {
        let emoji: String
        switch level {
        case .info: emoji = "ℹ️"
        case .debug: emoji = "🔍"
        case .warning: emoji = "⚠️"
        case .error: emoji = "❌"
        }
        
        let timestamp = getTimestamp()
        let logString = "[\(timestamp)] \(emoji) [\(category.rawValue)] \(message)"
        
        #if DEBUG
        print(logString)
        #endif
        
        let isTesting = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil || NSClassFromString("XCTestCase") != nil
        guard !isTesting else { return }
        
        // System Logger integration (iOS 14+)
        if #available(iOS 14.0, *) {
            let systemLogger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "info.radits.myswiftuiproject", category: category.rawValue)
            switch level {
            case .info: systemLogger.info("\(message, privacy: .public)")
            case .debug: systemLogger.debug("\(message, privacy: .public)")
            case .warning: systemLogger.warning("\(message, privacy: .public)")
            case .error: systemLogger.error("\(message, privacy: .public)")
            }
        }
    }
    
    private func getTimestamp() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss.SSS"
        return formatter.string(from: Date())
    }
    
    private enum LogLevel {
        case info
        case debug
        case warning
        case error
    }
}
