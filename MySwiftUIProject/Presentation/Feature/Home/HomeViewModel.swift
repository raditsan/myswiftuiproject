//
//  HomeViewModel.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation
import Combine

@MainActor
public final class HomeViewModel: ObservableObject {
    @Published public var posts: [Post] = []
    @Published public var searchText: String = ""
    @Published public var isLoading = false
    @Published public var errorMessage: String? = nil
    
    // Creating post form fields
    @Published public var isShowingCreateSheet = false
    @Published public var titleInput = ""
    @Published public var bodyInput = ""
    
    private let fetchPostsUseCase: FetchPostsUseCase
    private let createPostUseCase: CreatePostUseCase
    private let deletePostUseCase: DeletePostUseCase
    
    public var filteredPosts: [Post] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty {
            return posts
        } else {
            return posts.filter { $0.title.localizedCaseInsensitiveContains(query) || $0.body.localizedCaseInsensitiveContains(query) }
        }
    }
    
    public init(
        fetchPostsUseCase: FetchPostsUseCase = Container.shared.fetchPostsUseCase.resolve(),
        createPostUseCase: CreatePostUseCase = Container.shared.createPostUseCase.resolve(),
        deletePostUseCase: DeletePostUseCase = Container.shared.deletePostUseCase.resolve()
    ) {
        self.fetchPostsUseCase = fetchPostsUseCase
        self.createPostUseCase = createPostUseCase
        self.deletePostUseCase = deletePostUseCase
    }
    
    public func loadPosts(forceRefresh: Bool = false) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let fetched = try await fetchPostsUseCase.execute(forceRefresh: forceRefresh)
            self.posts = fetched
            AppLogger.shared.info("Loaded \(fetched.count) API posts successfully.", category: .network)
        } catch {
            self.errorMessage = error.localizedDescription
            AppLogger.shared.error("Failed to load API posts: \(error.localizedDescription)", category: .network)
        }
        
        isLoading = false
    }
    
    public func createPost() async {
        let trimmedTitle = titleInput.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedBody = bodyInput.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedTitle.isEmpty, !trimmedBody.isEmpty else {
            errorMessage = "Title and body cannot be empty"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let newPost = try await createPostUseCase.execute(title: trimmedTitle, body: trimmedBody)
            self.posts.insert(newPost, at: 0)
            self.titleInput = ""
            self.bodyInput = ""
            self.isShowingCreateSheet = false
            AppLogger.shared.info("Created post #\(newPost.id) successfully.", category: .network)
        } catch {
            errorMessage = error.localizedDescription
            AppLogger.shared.error("Failed to create post: \(error.localizedDescription)", category: .network)
        }
        
        isLoading = false
    }
    
    public func deletePost(at offsets: IndexSet) {
        for index in offsets {
            let post = filteredPosts[index]
            Task {
                do {
                    try await deletePostUseCase.execute(id: post.id)
                    // Update UI list safely on main actor
                    await MainActor.run {
                        self.posts.removeAll { $0.id == post.id }
                    }
                } catch {
                    AppLogger.shared.error("Failed to delete post: \(error.localizedDescription)", category: .network)
                }
            }
        }
    }
}
