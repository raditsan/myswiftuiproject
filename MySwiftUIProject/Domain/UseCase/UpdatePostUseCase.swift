//
//  UpdatePostUseCase.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public protocol UpdatePostUseCase: Sendable {
    func execute(id: Int, title: String, body: String) async throws -> PostEntity
}

public final class UpdatePostUseCaseImpl: UpdatePostUseCase {
    @Injected(\.postRepository) private var repository: PostRepository

    public init() {}

    public func execute(id: Int, title: String, body: String) async throws -> PostEntity {
        try await repository.updatePost(id: id, title: title, body: body)
    }
}
