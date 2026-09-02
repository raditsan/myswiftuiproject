//
//  DeeplinkLoaderView.swift
//  MySwiftUIProject
//
//  Created by raditsan on 02/09/26.
//

import SwiftUI

public struct DeeplinkLoaderView: View {
    @StateObject private var viewModel: DeeplinkLoaderViewModel
    @EnvironmentObject var router: AppRouter

    public init(entryPoint: DeeplinkEntryPoint = .general) {
        _viewModel = StateObject(wrappedValue: DeeplinkLoaderViewModel(entryPoint: entryPoint))
    }

    public init(flow: any DeeplinkFlow) {
        _viewModel = StateObject(wrappedValue: DeeplinkLoaderViewModel(flow: flow))
    }
    
    func dismiss() {
        router.dismissModal(animated: false)
    }

    public var body: some View {
        ZStack {
            Color(UIColor.black.withAlphaComponent(0.25))
                .ignoresSafeArea()

            if viewModel.isLoading {
                renderLoading
            } else if let errorMessage = viewModel.errorMessage {
                renderError(message: errorMessage)
            }
        }
        .task {
            await viewModel.execute(router: router)
        }
    }

    // MARK: - Subviews

    private var renderLoading: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.3)
                .tint(.indigo)

            Text(viewModel.loadingMessage)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
        }
        .padding(32)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(UIColor.secondarySystemGroupedBackground))
                .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 4)
        )
        .padding(.horizontal, 24)
    }

    private func renderError(message: String) -> some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 44))
                .foregroundColor(.orange)

            Text("Gagal Memuat Halaman")
                .font(.headline)
                .foregroundColor(.primary)

            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)

            HStack(spacing: 12) {
                Button("Kembali") {
                    if router.navigationController.viewControllers.count > 1 {
                        router.pop()
                    } else {
                        dismiss()
                    }
                }
                .buttonStyle(.bordered)
                .tint(.secondary)

                Button("Coba Lagi") {
                    viewModel.retry(router: router)
                }
                .buttonStyle(.borderedProminent)
                .tint(.indigo)
            }
            .padding(.top, 8)
        }
        .padding(28)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(UIColor.secondarySystemGroupedBackground))
                .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 4)
        )
        .padding(.horizontal, 24)
    }
}

#Preview {
    DeeplinkLoaderView()
}
