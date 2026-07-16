//
//  FetchPostsUseCase.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public protocol FetchPostsUseCase: Sendable {
    func execute(forceRefresh: Bool) async throws -> [PostEntity]
}

public final class FetchPostsUseCaseImpl: FetchPostsUseCase {
    @Injected(\.postRepository) private var repository: PostRepository

    public init() {}

    public func execute(forceRefresh: Bool) async throws -> [PostEntity] {
        try await repository.fetchPosts(forceRefresh: forceRefresh)
    }
}
