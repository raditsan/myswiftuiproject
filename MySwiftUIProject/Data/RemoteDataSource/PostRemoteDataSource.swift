//
//  PostRemoteDataSource.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public protocol PostRemoteDataSource: Sendable {
    func fetchPosts() async throws -> [PostDTO]
    func fetchPostDetail(id: Int) async throws -> PostDTO
    func createPost(dto: PostDTO) async throws -> PostDTO
    func updatePost(id: Int, dto: PostDTO) async throws -> PostDTO
    func deletePost(id: Int) async throws
}

public final class PostRemoteDataSourceImpl: PostRemoteDataSource, @unchecked Sendable {
    private let apiClient: APIClient
    
    public init(apiClient: APIClient = Container.shared.apiClient.resolve()) {
        self.apiClient = apiClient
    }
    
    public func fetchPosts() async throws -> [PostDTO] {
        try await apiClient.request(PostEndpoint.getPosts)
    }
    
    public func fetchPostDetail(id: Int) async throws -> PostDTO {
        try await apiClient.request(PostEndpoint.getPostDetail(id: id))
    }
    
    public func createPost(dto: PostDTO) async throws -> PostDTO {
        let encoder = JSONEncoder()
        let bodyData: Data
        do {
            bodyData = try encoder.encode(dto)
        } catch {
            throw NetworkError.badRequest
        }
        return try await apiClient.request(PostEndpoint.createPost(body: bodyData))
    }
    
    public func updatePost(id: Int, dto: PostDTO) async throws -> PostDTO {
        let encoder = JSONEncoder()
        let bodyData: Data
        do {
            bodyData = try encoder.encode(dto)
        } catch {
            throw NetworkError.badRequest
        }
        return try await apiClient.request(PostEndpoint.updatePost(id: id, body: bodyData))
    }
    
    public func deletePost(id: Int) async throws {
        let _: EmptyResponseDTO = try await apiClient.request(PostEndpoint.deletePost(id: id))
    }
}
