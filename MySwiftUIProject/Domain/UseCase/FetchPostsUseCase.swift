//
//  FetchPostsUseCase.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public protocol FetchPostsUseCase: Sendable {
    func execute(forceRefresh: Bool) async throws -> [Post]
}

public final class FetchPostsUseCaseImpl: FetchPostsUseCase {
    private let repository: PostRepository
    
    public init(repository: PostRepository = Container.shared.postRepository.resolve()) {
        self.repository = repository
    }
    
    public func execute(forceRefresh: Bool) async throws -> [Post] {
        try await repository.fetchPosts(forceRefresh: forceRefresh)
    }
}
