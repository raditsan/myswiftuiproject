//
//  CreatePostUseCase.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public protocol CreatePostUseCase: Sendable {
    func execute(title: String, body: String) async throws -> Post
}

public final class CreatePostUseCaseImpl: CreatePostUseCase {
    private let repository: PostRepository
    
    public init(repository: PostRepository = Container.shared.postRepository.resolve()) {
        self.repository = repository
    }
    
    public func execute(title: String, body: String) async throws -> Post {
        try await repository.createPost(title: title, body: body)
    }
}
