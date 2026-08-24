//
//  SplashView.swift
//  MySwiftUIProject
//
//  Created by Feature Generator on 24/08/26.
//

import SwiftUI

public struct SplashView: View {
    @StateObject var viewModel: SplashViewModel
    @EnvironmentObject var router: AppRouter
    @State private var logoScale: CGFloat = 0.7
    @State private var logoOpacity: Double = 0.0

    public init() {
        _viewModel = StateObject(wrappedValue: SplashViewModel())
    }

    public var body: some View {
        ZStack {
            Color.indigo.opacity(0.05)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(AppColor.gradient)
                        .frame(width: 110, height: 110)
                        .shadow(color: Color.indigo.opacity(0.3), radius: 16, x: 0, y: 8)

                    Image(systemName: "sparkles")
                        .font(.system(size: 52, weight: .semibold))
                        .foregroundColor(.white)
                }
                .scaleEffect(logoScale)
                .opacity(logoOpacity)

                VStack(spacing: 8) {
                    Text("MySwiftUIProject")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(AppColor.gradient)

                    Text("Clean Architecture & MVVM-R Engine")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
                .opacity(logoOpacity)

                Spacer()

                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .indigo))
                    .scaleEffect(1.2)
                    .padding(.bottom, 48)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.7, blendDuration: 0)) {
                logoScale = 1.0
                logoOpacity = 1.0
            }
            viewModel.onAppear(router: router)
        }
    }
}

public struct SplashView_Previews: PreviewProvider {
    public static var previews: some View {
        SplashView()
            .environmentObject(AppRouter())
    }
}
