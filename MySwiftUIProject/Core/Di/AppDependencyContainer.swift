//
//  AppDependencyContainer.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

/// A lightweight, thread-safe dependency injection container that mirrors Factory.
public final class Container: Sendable {
    /// The global shared container instance.
    public static let shared = Container()
    
    private let cache = ThreadSafeDictionary<String, Any>()
    private let overrides = ThreadSafeDictionary<String, Any>()
    
    public init() {}
    
    /// Resolves a dependency from a factory, caching it if marked as cached.
    public func resolve<T>(_ factory: Factory<T>) -> T {
        let key = factory.key
        if let overrideInstance = overrides.getValue(forKey: key) as? T {
            return overrideInstance
        }
        
        if factory.cached {
            if let cachedInstance = cache.getValue(forKey: key) as? T {
                return cachedInstance
            }
            let instance = factory.resolver()
            cache.setValue(instance, forKey: key)
            return instance
        }
        
        return factory.resolver()
    }
    
    /// Registers a specific instance override for testing.
    public func register<T>(_ type: T.Type, _ instance: T) {
        let key = String(reflecting: T.self)
        overrides.setValue(instance, forKey: key)
    }
    
    /// Clears all cached dependencies. Useful for resetting state in unit tests.
    public func reset() {
        cache.removeAll()
        overrides.removeAll()
    }
}

/// A thread-safe dictionary helper for concurrency safety in Swift 6.
private final class ThreadSafeDictionary<Key: Hashable, Value>: @unchecked Sendable {
    private var dictionary = [Key: Value]()
    private let lock = NSRecursiveLock()
    
    func getValue(forKey key: Key) -> Value? {
        lock.lock()
        defer { lock.unlock() }
        return dictionary[key]
    }
    
    func setValue(_ value: Value, forKey key: Key) {
        lock.lock()
        defer { lock.unlock() }
        dictionary[key] = value
    }
    
    func removeAll() {
        lock.lock()
        defer { lock.unlock() }
        dictionary.removeAll()
    }
}

/// A definition of a dependency resolver in the Container.
public struct Factory<T>: Sendable {
    fileprivate let key: String
    fileprivate let cached: Bool
    fileprivate let resolver: @Sendable () -> T
    
    /// Initializes a factory.
    /// - Parameters:
    ///   - cached: If true, the resolved instance will be cached (acting as a singleton).
    ///   - resolver: The closure returning the dependency.
    public init(cached: Bool = false, _ resolver: @escaping @Sendable () -> T) {
        self.key = String(reflecting: T.self)
        self.cached = cached
        self.resolver = resolver
    }
    
    /// Resolves the dependency using the shared container.
    public func resolve() -> T {
        Container.shared.resolve(self)
    }
}

/// A property wrapper that resolves a dependency from the shared container.
@propertyWrapper
public struct Injected<T> {
    private let keyPath: KeyPath<Container, Factory<T>>
    
    public init(_ keyPath: KeyPath<Container, Factory<T>>) {
        self.keyPath = keyPath
    }
    
    public var wrappedValue: T {
        Container.shared[keyPath: keyPath].resolve()
    }
}

// MARK: - Dependency Registrations
extension Container {
    // MARK: - Core & Network
    public var requestBuilder: Factory<RequestBuilder> {
        Factory(cached: true) { DefaultRequestBuilder() }
    }
    
    public var apiClient: Factory<APIClient> {
        Factory(cached: true) { URLSessionAPIClient() }
    }
    
    public var imageCache: Factory<ImageCache> {
        Factory(cached: true) { InMemoryImageCache() }
    }
    
    // MARK: - Data Sources
    public var postRemoteDataSource: Factory<PostRemoteDataSource> {
        Factory(cached: true) { PostRemoteDataSourceImpl() }
    }
    
    public var postLocalDataSource: Factory<PostLocalDataSource> {
        Factory(cached: true) { InMemoryPostLocalDataSource() }
    }
    
    // MARK: - Mapper
    public var postMapper: Factory<PostMapper> {
        Factory(cached: true) { PostMapper() }
    }
    
    // MARK: - Repository
    public var postRepository: Factory<PostRepository> {
        Factory(cached: true) { PostRepositoryImpl() }
    }
    
    // MARK: - Use Cases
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
