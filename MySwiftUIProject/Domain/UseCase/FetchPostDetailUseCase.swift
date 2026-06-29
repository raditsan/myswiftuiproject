//
//  FetchPostDetailUseCase.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public protocol FetchPostDetailUseCase: Sendable {
    func execute(id: Int) async throws -> Post
}

public final class FetchPostDetailUseCaseImpl: FetchPostDetailUseCase {
    private let repository: PostRepository
    
    public init(repository: PostRepository = Container.shared.postRepository.resolve()) {
        self.repository = repository
    }
    
    public func execute(id: Int) async throws -> Post {
        try await repository.fetchPostDetail(id: id)
    }
}
