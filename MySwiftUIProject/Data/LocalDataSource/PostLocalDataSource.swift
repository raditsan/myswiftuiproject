//
//  PostLocalDataSource.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public protocol PostLocalDataSource: Sendable {
    func getPosts() -> [PostEntity]
    func getPostDetail(id: Int) -> PostEntity?
    func savePosts(_ posts: [PostEntity])
    func savePost(_ post: PostEntity)
    func deletePost(id: Int)
    func clearCache()
}

public final class InMemoryPostLocalDataSource: PostLocalDataSource, @unchecked Sendable {
    private var cachedPosts: [PostEntity] = []
    private let lock = NSRecursiveLock()

    public init() {}

    public func getPosts() -> [PostEntity] {
        lock.lock()
        defer { lock.unlock() }
        return cachedPosts
    }

    public func getPostDetail(id: Int) -> PostEntity? {
        lock.lock()
        defer { lock.unlock() }
        return cachedPosts.first { $0.id == id }
    }

    public func savePosts(_ posts: [PostEntity]) {
        lock.lock()
        defer { lock.unlock() }
        self.cachedPosts = posts
    }

    public func savePost(_ post: PostEntity) {
        lock.lock()
        defer { lock.unlock() }
        if let index = cachedPosts.firstIndex(where: { $0.id == post.id }) {
            cachedPosts[index] = post
        } else {
            cachedPosts.insert(post, at: 0)
        }
    }

    public func deletePost(id: Int) {
        lock.lock()
        defer { lock.unlock() }
        cachedPosts.removeAll { $0.id == id }
    }

    public func clearCache() {
        lock.lock()
        defer { lock.unlock() }
        cachedPosts.removeAll()
    }
}
