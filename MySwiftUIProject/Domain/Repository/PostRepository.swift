//
//  PostRepository.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public protocol PostRepository: Sendable {
    func fetchPosts(forceRefresh: Bool) async throws -> [Post]
    func fetchPostDetail(id: Int) async throws -> Post
    func createPost(title: String, body: String) async throws -> Post
    func updatePost(id: Int, title: String, body: String) async throws -> Post
    func deletePost(id: Int) async throws
}
