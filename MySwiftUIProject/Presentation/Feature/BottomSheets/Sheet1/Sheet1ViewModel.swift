//
//  Sheet1ViewModel.swift
//  MySwiftUIProject
//
//  Created by raditsan on 31/08/26.
//

import SwiftUI
import Combine

@MainActor
public final class Sheet1ViewModel: ObservableObject {
    @Published public var counter: Int = 0
    public init() {}
}
