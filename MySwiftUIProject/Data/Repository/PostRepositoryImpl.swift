//
//  PostRepositoryImpl.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public actor PostRepositoryImpl: PostRepository {
    @Injected(\.postRemoteDataSource) private var remoteDataSource
    @Injected(\.postLocalDataSource) private var localDataSource
    @Injected(\.postMapper) private var mapper

    private var hasLoadedInitialPosts = false

    public init() {}

    public func fetchPosts(forceRefresh: Bool) async throws -> [PostEntity] {
        let shouldFetch = forceRefresh || !hasLoadedInitialPosts || localDataSource.getPosts().isEmpty

        if shouldFetch {
            do {
                let dtos = try await remoteDataSource.fetchPosts()
                let domainPosts = dtos.map { mapper.mapToDomain($0) }

                localDataSource.savePosts(domainPosts)

                self.hasLoadedInitialPosts = true

            } catch let error as NetworkError {
                throw RepositoryError.remoteError(error)
            } catch {
                throw RepositoryError.remoteError(.unknown(error))
            }
        }

        return localDataSource.getPosts()
    }

    public func fetchPostDetail(id: Int) async throws -> PostEntity {
        if let cached = localDataSource.getPostDetail(id: id) {
            return cached
        }

        do {
            let dto = try await remoteDataSource.fetchPostDetail(id: id)
            let domainPost = mapper.mapToDomain(dto)
            localDataSource.savePost(domainPost)
            return domainPost
        } catch let error as NetworkError {
            throw RepositoryError.remoteError(error)
        } catch {
            throw RepositoryError.remoteError(.unknown(error))
        }
    }

    public func createPost(title: String, body: String) async throws -> PostEntity {
        let requestDTO = PostDTO(id: nil, title: title, body: body, userId: 1)

        do {
            let createdDTO = try await remoteDataSource.createPost(dto: requestDTO)
            let createdPost = mapper.mapToDomain(createdDTO)

            // Mock a unique ID if JSONPlaceholder returns a generic/duplicate ID like 101
            let nextId = (localDataSource.getPosts().map { $0.id }.max() ?? 100) + 1

            let postWithUniqueId = PostEntity(id: nextId, title: createdPost.title, body: createdPost.body)
            localDataSource.savePost(postWithUniqueId)

            AppLogger.shared.info("Created post successfully. Cache size: \(localDataSource.getPosts().count)", category: .general)
            return postWithUniqueId
        } catch let error as NetworkError {
            throw RepositoryError.remoteError(error)
        } catch {
            throw RepositoryError.remoteError(.unknown(error))
        }
    }

    public func updatePost(id: Int, title: String, body: String) async throws -> PostEntity {
        let requestDTO = PostDTO(id: id, title: title, body: body, userId: 1)

        var updatedTitle = title
        var updatedBody = body

        do {
            if id <= 100 {
                let updatedDTO = try await remoteDataSource.updatePost(id: id, dto: requestDTO)
                let remoteUpdated = mapper.mapToDomain(updatedDTO)
                updatedTitle = remoteUpdated.title
                updatedBody = remoteUpdated.body
            }
        } catch let error as NetworkError {
            // swiftlint:disable:next line_length
            AppLogger.shared.error("Remote PUT call failed: \(error.localizedDescription). Proceeding with local updates.", category: .network)
        } catch {
            // swiftlint:disable:next line_length
            AppLogger.shared.error("Remote PUT call failed: \(error.localizedDescription). Proceeding with local updates.", category: .network)
        }

        let updatedPost = PostEntity(id: id, title: updatedTitle, body: updatedBody)
        localDataSource.savePost(updatedPost)

        AppLogger.shared.info("Updated post \(id) successfully.", category: .general)
        return updatedPost
    }

    public func deletePost(id: Int) async throws {
        do {
            if id <= 100 {
                try await remoteDataSource.deletePost(id: id)
            }
        } catch let error as NetworkError {
            // swiftlint:disable:next line_length
            AppLogger.shared.error("Remote DELETE call failed: \(error.localizedDescription). Proceeding with local deletion.", category: .network)
        } catch {
            // swiftlint:disable:next line_length
            AppLogger.shared.error("Remote DELETE call failed: \(error.localizedDescription). Proceeding with local deletion.", category: .network)
        }

        localDataSource.deletePost(id: id)
        AppLogger.shared.info("Deleted post \(id) successfully.", category: .general)
    }
}
