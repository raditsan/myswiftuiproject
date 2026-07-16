//
//  PostRepository.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public protocol PostRepository: Sendable {
    func fetchPosts(forceRefresh: Bool) async throws -> [PostEntity]
    func fetchPostDetail(id: Int) async throws -> PostEntity
    func createPost(title: String, body: String) async throws -> PostEntity
    func updatePost(id: Int, title: String, body: String) async throws -> PostEntity
    func deletePost(id: Int) async throws
}
