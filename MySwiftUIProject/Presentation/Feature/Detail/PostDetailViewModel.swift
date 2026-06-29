//
//  PostDetailViewModel.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation
import Combine

@MainActor
public final class PostDetailViewModel: ObservableObject {
    @Published public var post: Post
    @Published public var titleInput: String = ""
    @Published public var bodyInput: String = ""
    @Published public var isLoading = false
    @Published public var errorMessage: String? = nil
    @Published public var isShowingEditSheet = false
    
    private let updatePostUseCase: UpdatePostUseCase
    private let deletePostUseCase: DeletePostUseCase
    
    public init(
        post: Post,
        updatePostUseCase: UpdatePostUseCase = Container.shared.updatePostUseCase.resolve(),
        deletePostUseCase: DeletePostUseCase = Container.shared.deletePostUseCase.resolve()
    ) {
        self.post = post
        self.titleInput = post.title
        self.bodyInput = post.body
        self.updatePostUseCase = updatePostUseCase
        self.deletePostUseCase = deletePostUseCase
    }
    
    public func updatePost() async {
        let trimmedTitle = titleInput.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedBody = bodyInput.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedTitle.isEmpty, !trimmedBody.isEmpty else {
            errorMessage = "Title and body cannot be empty"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let updated = try await updatePostUseCase.execute(id: post.id, title: trimmedTitle, body: trimmedBody)
            self.post = updated
            self.isShowingEditSheet = false
            AppLogger.shared.info("Successfully updated post \(post.id)", category: .general)
        } catch {
            errorMessage = error.localizedDescription
            AppLogger.shared.error("Failed to update post \(post.id): \(error.localizedDescription)", category: .network)
        }
        
        isLoading = false
    }
    
    public func deletePost() async -> Bool {
        isLoading = true
        errorMessage = nil
        
        do {
            try await deletePostUseCase.execute(id: post.id)
            AppLogger.shared.info("Successfully deleted post \(post.id)", category: .general)
            isLoading = false
            return true
        } catch {
            errorMessage = error.localizedDescription
            AppLogger.shared.error("Failed to delete post \(post.id): \(error.localizedDescription)", category: .network)
            isLoading = false
            return false
        }
    }
}
