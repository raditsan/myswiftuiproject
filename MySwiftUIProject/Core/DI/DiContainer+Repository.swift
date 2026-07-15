//
//  DiContainer+Repository.swift
//  MySwiftUIProject
//
//  Created by raditsan on 14/07/26.
//

import Foundation

// MARK: - Repository Registrations
extension Container {
    public var postRepository: Factory<PostRepository> {
        Factory(cached: true) { PostRepositoryImpl() }
    }
}
