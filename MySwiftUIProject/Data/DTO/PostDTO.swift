//
//  PostDTO.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import Foundation

public struct PostDTO: Codable, Sendable {
    public let id: Int?
    public let title: String
    public let body: String
    public let userId: Int
    
    public init(id: Int?, title: String, body: String, userId: Int) {
        self.id = id
        self.title = title
        self.body = body
        self.userId = userId
    }
}
