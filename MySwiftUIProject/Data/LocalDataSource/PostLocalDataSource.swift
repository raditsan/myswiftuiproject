//
//  PostLocalDataSource.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public protocol PostLocalDataSource: Sendable {
    func getPosts() -> [Post]
    func getPostDetail(id: Int) -> Post?
    func savePosts(_ posts: [Post])
    func savePost(_ post: Post)
    func deletePost(id: Int)
    func clearCache()
}

public final class InMemoryPostLocalDataSource: PostLocalDataSource, @unchecked Sendable {
    private var cachedPosts: [Post] = []
    private let lock = NSRecursiveLock()
    
    public init() {}
    
    public func getPosts() -> [Post] {
        lock.lock()
        defer { lock.unlock() }
        return cachedPosts
    }
    
    public func getPostDetail(id: Int) -> Post? {
        lock.lock()
        defer { lock.unlock() }
        return cachedPosts.first { $0.id == id }
    }
    
    public func savePosts(_ posts: [Post]) {
        lock.lock()
        defer { lock.unlock() }
        self.cachedPosts = posts
    }
    
    public func savePost(_ post: Post) {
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
