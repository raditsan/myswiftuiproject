//
//  MySwiftUIProjectTests.swift
//  MySwiftUIProjectTests
//
//  Created by raditsan on 30/06/26.
//

import XCTest
import Combine
@testable import MySwiftUIProject

@MainActor
final class MySwiftUIProjectTests: XCTestCase {

    override func setUpWithError() throws {
        Container.shared.reset()
    }

    override func tearDownWithError() throws {
        Container.shared.reset()
    }

    // MARK: - Use Cases / Domain Tests

    func testFetchPostsUseCase() async throws {
        // Given
        let mockRepo = MockPostRepository()
        let expectedPost = Post(id: 1, title: "Test Title", body: "Test Body")
        mockRepo.posts = [expectedPost]
        
        let useCase = FetchPostsUseCaseImpl(repository: mockRepo)
        
        // When
        let posts = try await useCase.execute(forceRefresh: false)
        
        // Then
        XCTAssertEqual(posts.count, 1)
        XCTAssertEqual(posts.first?.title, "Test Title")
        XCTAssertTrue(mockRepo.fetchPostsCalled)
    }
    
    func testCreatePostUseCase() async throws {
        // Given
        let mockRepo = MockPostRepository()
        let useCase = CreatePostUseCaseImpl(repository: mockRepo)
        
        // When
        let savedPost = try await useCase.execute(title: "New Post Title", body: "New Post Body")
        
        // Then
        XCTAssertTrue(mockRepo.createPostCalled)
        XCTAssertEqual(savedPost.title, "New Post Title")
    }
    
    // MARK: - Repository / Data Layer Tests
    
    func testRepositoryFetchesFromRemoteAndCachesLocally() async throws {
        // Given
        let mockRemote = MockPostRemoteDataSource()
        let mockLocal = MockPostLocalDataSource()
        let mapper = PostMapper()
        
        let dto = PostDTO(id: 1, title: "Remote Title", body: "Remote Body", userId: 1)
        mockRemote.posts = [dto]
        
        Container.shared.register(PostRemoteDataSource.self, mockRemote)
        Container.shared.register(PostLocalDataSource.self, mockLocal)
        Container.shared.register(PostMapper.self, mapper)
        
        let repo = PostRepositoryImpl()
        
        // When
        let posts = try await repo.fetchPosts(forceRefresh: true)
        
        // Then
        XCTAssertEqual(posts.count, 1)
        XCTAssertEqual(posts.first?.title, "Remote Title")
        XCTAssertEqual(mockLocal.getPosts().count, 1)
        XCTAssertEqual(mockLocal.getPosts().first?.title, "Remote Title")
    }

    // MARK: - ViewModel Tests
    
    @MainActor
    func testHomeViewModelStatsAndBindings() async {
        // Given
        let mockFetch = MockFetchPostsUseCase()
        let mockCreate = MockCreatePostUseCase()
        let mockDelete = MockDeletePostUseCase()
        
        let post1 = Post(id: 1, title: "Alpha Post", body: "Hello body")
        let post2 = Post(id: 2, title: "Beta Post", body: "World body")
        mockFetch.posts = [post1, post2]
        
        // When
        let viewModel = HomeViewModel(
            fetchPostsUseCase: mockFetch,
            createPostUseCase: mockCreate,
            deletePostUseCase: mockDelete
        )
        await viewModel.loadPosts()
        
        // Assert initial load
        XCTAssertEqual(viewModel.posts.count, 2)
        
        // Test search filter
        viewModel.searchText = "Alpha"
        XCTAssertEqual(viewModel.filteredPosts.count, 1)
        XCTAssertEqual(viewModel.filteredPosts.first?.title, "Alpha Post")
        
        // Test delete post trigger
        viewModel.deletePost(at: IndexSet(integer: 0))
        // Wait a split second for background task to dispatch trigger
        try? await Task.sleep(nanoseconds: 50_000_000)
        XCTAssertTrue(mockDelete.deleteCalled)
    }
}

// MARK: - Mocks

final class MockAPIClient: APIClient, @unchecked Sendable {
    var mockData: Data?
    var shouldFail = false
    
    func setResponse<T: Encodable>(_ response: T) {
        mockData = try? JSONEncoder().encode(response)
    }
    
    func request<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T {
        if shouldFail {
            throw NetworkError.badRequest
        }
        if let data = mockData {
            if T.self is EmptyResponseDTO.Type {
                return EmptyResponseDTO() as! T
            }
            return try JSONDecoder().decode(T.self, from: data)
        }
        throw NetworkError.unknown(NSError(domain: "MockAPIClient", code: -1))
    }
}

final class MockPostRemoteDataSource: PostRemoteDataSource, @unchecked Sendable {
    var posts: [PostDTO] = []
    var shouldFail = false
    var createCalled = false
    var updateCalled = false
    var deleteCalled = false
    
    func fetchPosts() async throws -> [PostDTO] {
        if shouldFail { throw NetworkError.badRequest }
        return posts
    }
    
    func fetchPostDetail(id: Int) async throws -> PostDTO {
        if shouldFail { throw NetworkError.badRequest }
        if let post = posts.first(where: { $0.id == id }) {
            return post
        }
        throw NetworkError.notFound
    }
    
    func createPost(dto: PostDTO) async throws -> PostDTO {
        createCalled = true
        if shouldFail { throw NetworkError.badRequest }
        let newDTO = PostDTO(id: 101, title: dto.title, body: dto.body, userId: dto.userId)
        posts.append(newDTO)
        return newDTO
    }
    
    func updatePost(id: Int, dto: PostDTO) async throws -> PostDTO {
        updateCalled = true
        if shouldFail { throw NetworkError.badRequest }
        return dto
    }
    
    func deletePost(id: Int) async throws {
        deleteCalled = true
        if shouldFail { throw NetworkError.badRequest }
    }
}

final class MockPostLocalDataSource: PostLocalDataSource, @unchecked Sendable {
    var posts: [Post] = []
    var clearCalled = false
    
    func getPosts() -> [Post] {
        return posts
    }
    
    func getPostDetail(id: Int) -> Post? {
        return posts.first { $0.id == id }
    }
    
    func savePosts(_ posts: [Post]) {
        self.posts = posts
    }
    
    func savePost(_ post: Post) {
        if let index = posts.firstIndex(where: { $0.id == post.id }) {
            posts[index] = post
        } else {
            posts.insert(post, at: 0)
        }
    }
    
    func deletePost(id: Int) {
        posts.removeAll { $0.id == id }
    }
    
    func clearCache() {
        clearCalled = true
        posts.removeAll()
    }
}

final class MockPostRepository: PostRepository, @unchecked Sendable {
    var posts: [Post] = []
    var fetchPostsCalled = false
    var fetchPostDetailCalled = false
    var createPostCalled = false
    var updatePostCalled = false
    var deletePostCalled = false
    
    func fetchPosts(forceRefresh: Bool) async throws -> [Post] {
        fetchPostsCalled = true
        return posts
    }
    
    func fetchPostDetail(id: Int) async throws -> Post {
        fetchPostDetailCalled = true
        if let post = posts.first(where: { $0.id == id }) {
            return post
        }
        throw RepositoryError.notFound
    }
    
    func createPost(title: String, body: String) async throws -> Post {
        createPostCalled = true
        let newPost = Post(id: 101, title: title, body: body)
        posts.append(newPost)
        return newPost
    }
    
    func updatePost(id: Int, title: String, body: String) async throws -> Post {
        updatePostCalled = true
        let updated = Post(id: id, title: title, body: body)
        if let idx = posts.firstIndex(where: { $0.id == id }) {
            posts[idx] = updated
        }
        return updated
    }
    
    func deletePost(id: Int) async throws {
        deletePostCalled = true
        posts.removeAll { $0.id == id }
    }
}

final class MockFetchPostsUseCase: FetchPostsUseCase {
    var posts: [Post] = []
    func execute(forceRefresh: Bool) async throws -> [Post] {
        return posts
    }
}

final class MockCreatePostUseCase: CreatePostUseCase {
    func execute(title: String, body: String) async throws -> Post {
        return Post(id: 999, title: title, body: body)
    }
}

final class MockDeletePostUseCase: DeletePostUseCase {
    var deleteCalled = false
    func execute(id: Int) async throws {
        deleteCalled = true
    }
}
