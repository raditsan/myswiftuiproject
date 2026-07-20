//
//  View+Ext.swift
//  MySwiftUIProject
//
//  Created by raditsan on 17/07/26.
//

import SwiftUI

extension View {
    func onShake(perform action: @escaping () -> Void) -> some View {
        onReceive(NotificationCenter.default.publisher(
            for: .deviceShake
        )) { _ in
            action()
        }
    }
}
