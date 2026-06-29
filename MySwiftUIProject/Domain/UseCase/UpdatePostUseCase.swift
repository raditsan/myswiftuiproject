//
//  UpdatePostUseCase.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public protocol UpdatePostUseCase: Sendable {
    func execute(id: Int, title: String, body: String) async throws -> Post
}

public final class UpdatePostUseCaseImpl: UpdatePostUseCase {
    private let repository: PostRepository
    
    public init(repository: PostRepository = Container.shared.postRepository.resolve()) {
        self.repository = repository
    }
    
    public func execute(id: Int, title: String, body: String) async throws -> Post {
        try await repository.updatePost(id: id, title: title, body: body)
    }
}
