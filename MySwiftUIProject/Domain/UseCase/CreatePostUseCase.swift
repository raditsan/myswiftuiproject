//
//  CreatePostUseCase.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public protocol CreatePostUseCase: Sendable {
    func execute(title: String, body: String) async throws -> PostEntity
}

public final class CreatePostUseCaseImpl: CreatePostUseCase {
    @Injected(\.postRepository) private var repository: PostRepository

    public init() {}

    public func execute(title: String, body: String) async throws -> PostEntity {
        try await repository.createPost(title: title, body: body)
    }
}
