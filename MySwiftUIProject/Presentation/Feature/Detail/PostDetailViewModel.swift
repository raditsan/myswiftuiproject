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
    @Published public var state: ViewState<PostEntity> = .idle
    @Published public var titleInput: String = ""
    @Published public var bodyInput: String = ""
    @Published public var isLoading = false
    @Published public var errorMessage: String?
    @Published public var isShowingEditSheet = false

    public let postId: Int

    @Injected(\.fetchPostDetailUseCase) private var fetchPostDetailUseCase
    @Injected(\.updatePostUseCase) private var updatePostUseCase
    @Injected(\.deletePostUseCase) private var deletePostUseCase

    /// Init from full entity (existing flow from HomeView)
    public init(post: PostEntity) {
        self.postId = post.id
        self.state = .success(post)
        self.titleInput = post.title
        self.bodyInput = post.body
    }

    /// Init from ID only (deeplink flow)
    public init(postId: Int) {
        self.postId = postId
        self.state = .loading
    }

    /// Computed property for easy access to post data
    public var post: PostEntity? {
        if case .success(let post) = state { return post }
        return nil
    }

    /// Fetches the post from API when initialized with ID only.
    /// No-op when already loaded via full entity init.
    public func loadPost() async {
        guard case .loading = state else { return }
        do {
            let post = try await fetchPostDetailUseCase.execute(id: postId)
            self.state = .success(post)
            self.titleInput = post.title
            self.bodyInput = post.body
        } catch {
            self.state = .error(error.localizedDescription)
        }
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
            let updated = try await updatePostUseCase.execute(id: postId, title: trimmedTitle, body: trimmedBody)
            self.state = .success(updated)
            self.isShowingEditSheet = false
            AppLogger.shared.info("Successfully updated post \(postId)", category: .general)
        } catch {
            errorMessage = error.localizedDescription
            AppLogger.shared.error("Failed to update post \(postId): \(error.localizedDescription)", category: .network)
        }

        isLoading = false
    }

    public func deletePost() async -> Bool {
        isLoading = true
        errorMessage = nil

        do {
            try await deletePostUseCase.execute(id: postId)
            AppLogger.shared.info("Successfully deleted post \(postId)", category: .general)
            isLoading = false
            return true
        } catch {
            errorMessage = error.localizedDescription
            AppLogger.shared.error("Failed to delete post \(postId): \(error.localizedDescription)", category: .network)
            isLoading = false
            return false
        }
    }
}
