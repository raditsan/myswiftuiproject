//
//  FetchPostDetailUseCase.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public protocol FetchPostDetailUseCase: Sendable {
    func execute(id: Int) async throws -> PostEntity
}

public final class FetchPostDetailUseCaseImpl: FetchPostDetailUseCase {
    @Injected(\.postRepository) private var repository: PostRepository

    public init() {}

    public func execute(id: Int) async throws -> PostEntity {
        try await repository.fetchPostDetail(id: id)
    }
}
