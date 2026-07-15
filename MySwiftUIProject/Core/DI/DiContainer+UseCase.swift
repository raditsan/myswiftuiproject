//
//  DiContainer+UseCase.swift
//  MySwiftUIProject
//
//  Created by raditsan on 14/07/26.
//

import Foundation

// MARK: - Use Case Registrations
extension Container {
    public var fetchPostsUseCase: Factory<FetchPostsUseCase> {
        Factory { FetchPostsUseCaseImpl() }
    }

    public var fetchPostDetailUseCase: Factory<FetchPostDetailUseCase> {
        Factory { FetchPostDetailUseCaseImpl() }
    }

    public var createPostUseCase: Factory<CreatePostUseCase> {
        Factory { CreatePostUseCaseImpl() }
    }

    public var updatePostUseCase: Factory<UpdatePostUseCase> {
        Factory { UpdatePostUseCaseImpl() }
    }

    public var deletePostUseCase: Factory<DeletePostUseCase> {
        Factory { DeletePostUseCaseImpl() }
    }
}
