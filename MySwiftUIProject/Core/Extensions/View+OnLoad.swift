//
//  View+OnLoad.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import SwiftUI

public struct ViewOnLoadModifier: ViewModifier {
    @State private var hasLoaded = false
    let action: () -> Void
    
    public func body(content: Content) -> some View {
        content.onAppear {
            if !hasLoaded {
                hasLoaded = true
                action()
            }
        }
    }
}

public extension View {
    func onLoad(perform action: @escaping () -> Void) -> some View {
        modifier(ViewOnLoadModifier(action: action))
    }
}
