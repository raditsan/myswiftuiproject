//
//  PostMapper.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public final class PostMapper: Sendable {
    public init() {}
    
    public func mapToDomain(_ dto: PostDTO) -> Post {
        Post(
            id: dto.id ?? 0,
            title: dto.title,
            body: dto.body
        )
    }
    
    public func mapToDTO(_ entity: Post) -> PostDTO {
        PostDTO(
            id: entity.id,
            title: entity.title,
            body: entity.body,
            userId: 1
        )
    }
}
