//
//  AppContainerView.swift
//  MySwiftUIProject
//
//  Created by raditsan on 24/08/26.
//

import SwiftUI

public struct AppContainerView<Content: View>: View {
    let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
