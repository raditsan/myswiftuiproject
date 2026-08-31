//
//  Sheet1View.swift
//  MySwiftUIProject
//
//  Created by raditsan on 31/08/26.
//

import SwiftUI

public struct Sheet1View: View {
    @StateObject private var viewModel = Sheet1ViewModel()
    @EnvironmentObject private var router: AppRouter

    public init() {}

    public var body: some View {
        VStack(spacing: 20) {
            Capsule()
                .fill(Color.secondary.opacity(0.3))
                .frame(width: 36, height: 5)
                .padding(.top, 8)

            Text("Sheet 1")
                .font(.headline)

            Text("Counter: \(viewModel.counter)")
                .font(.title2)

            HStack(spacing: 16) {
                Button("Increment") {
                    viewModel.counter += 1
                }
                .buttonStyle(.borderedProminent)

                Button("Dismiss") {
                    router.dismissModal()
                }
                .buttonStyle(.bordered)
            }

            Spacer()
        }
        .padding()
    }
}
