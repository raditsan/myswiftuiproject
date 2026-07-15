//
//  AppConstants.swift
//  MySwiftUIProject
//
//  Created by raditsan on 15/07/26.
//

import Foundation

/// A centralized namespace for project-wide static constants.
public enum AppConstants {
    
    public enum Developer {
        public static let name = "Raditsan"
        public static let linkedinURL = URL(string: "https://www.linkedin.com/in/raditsan/")!
    }
    
    public enum Contact {
        public static let supportEmail = "admin@mail.app"
        public static let supportEmailURL = URL(string: "mailto:\(supportEmail)")!
    }
    
    public enum Legal {
        public static let privacyPolicyURL = URL(string: "https://sites.google.com/view/privacy-scan-document-pdf")!
    }
}
