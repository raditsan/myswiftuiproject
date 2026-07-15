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
    @Injected(\.postRepository) private var repository: PostRepository

    public init() {}

    public func execute(id: Int) async throws {
        try await repository.deletePost(id: id)
    }
}
