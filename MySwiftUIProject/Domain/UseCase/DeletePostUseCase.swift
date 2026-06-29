//
//  DeletePostUseCase.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public protocol DeletePostUseCase: Sendable {
    func execute(id: Int) async throws
}

public final class DeletePostUseCaseImpl: DeletePostUseCase {
    private let repository: PostRepository
    
    public init(repository: PostRepository = Container.shared.postRepository.resolve()) {
        self.repository = repository
    }
    
    public func execute(id: Int) async throws {
        try await repository.deletePost(id: id)
    }
}
