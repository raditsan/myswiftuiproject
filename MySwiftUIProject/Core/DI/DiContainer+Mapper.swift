//
//  DiContainer+Mapper.swift
//  MySwiftUIProject
//
//  Created by raditsan on 14/07/26.
//

import Foundation

// MARK: - Mapper Registrations
extension Container {
    public var postMapper: Factory<PostMapper> {
        Factory(cached: true) { PostMapper() }
    }
}
