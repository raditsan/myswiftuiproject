//
//  PostEntity.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public struct PostEntity: Codable, Identifiable, Equatable, Hashable, Sendable {
    public let id: Int
    public var title: String
    public var body: String

    public init(id: Int, title: String, body: String) {
        self.id = id
        self.title = title
        self.body = body
    }
}
