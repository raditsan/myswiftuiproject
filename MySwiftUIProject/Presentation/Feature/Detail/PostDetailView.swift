//
//  PostDetailView.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import SwiftUI

public struct PostDetailView: View {
    @StateObject private var viewModel: PostDetailViewModel
    @EnvironmentObject var router: AppRouter
    @State private var isShowingDeleteAlert = false

    /// Init from full entity (existing flow from HomeView)
    public init(post: PostEntity) {
        _viewModel = StateObject(wrappedValue: PostDetailViewModel(post: post))
    }

    /// Init from ID only (deeplink flow)
    public init(postId: Int) {
        _viewModel = StateObject(wrappedValue: PostDetailViewModel(postId: postId))
    }

    public var body: some View {
        Group {
            switch viewModel.state {
            case .idle, .loading:
                VStack(spacing: 16) {
                    ProgressView()
                        .tint(.indigo)
                    Text("Loading post...")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .error(let message):
                VStack(spacing: 16) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.largeTitle)
                        .foregroundColor(.orange)
                    Text("Failed to load post")
                        .font(.headline)
                    Text(message)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    Button("Retry") {
                        viewModel.state = .loading
                        Task { await viewModel.loadPost() }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.indigo)
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .success(let post):
                postDetailContent(post: post)
            case .empty:
                EmptyView()
            }
        }
        .background(Color(UIColor.systemGroupedBackground).ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.loadPost() }
    }

    // MARK: - Post Detail Content

    @ViewBuilder
    private func postDetailContent(post: PostEntity) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header Area
                VStack(alignment: .leading, spacing: 8) {
                    Text("API CRUD Post #\(post.id)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.indigo)
                        .textCase(.uppercase)

                    Text(post.title)
                        .font(.title2)
                        .fontWeight(.black)
                        .foregroundColor(.primary)
                }
                // Header Image
                RemoteImage(url: URL(string: "https://picsum.photos/id/\((post.id % 50) + 10)/600/400")) { image in
                    image
                        .resizable().scaledToFill()
                        .frame(height: 200)
                        .clipped()
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)
                } placeholder: {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.systemGray6)
                        .frame(height: 200)
                        .overlay(
                            ProgressView()
                                .tint(.indigo)
                        )
                }
                .padding(.horizontal)

                // Body content Card
                VStack(alignment: .leading, spacing: 16) {
                    Text(post.body)
                        .font(.body)
                        .foregroundColor(.secondary)
                        .lineSpacing(6)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(20)
                .background(Color(UIColor.secondarySystemGroupedBackground))
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 4)
                .padding(.horizontal)

                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.horizontal)
                }
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button(action: {
                    viewModel.titleInput = post.title
                    viewModel.bodyInput = post.body
                    viewModel.isShowingEditSheet = true
                }) {
                    Image(systemName: "pencil")
                        .foregroundColor(.indigo)
                }

                Button(action: {
                    isShowingDeleteAlert = true
                }) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
            }
        }
        .alert(isPresented: $isShowingDeleteAlert) {
            deletePostAlert
        }
        .sheet(isPresented: $viewModel.isShowingEditSheet) {
            editPostSheet
        }
    }

    // MARK: - Delete Alert

    private var deletePostAlert: Alert {
        Alert(
            title: Text("Delete Post"),
            // swiftlint:disable:next line_length
            message: Text("Are you sure you want to delete this post? This operation will notify the API and update the local database cache."),
            primaryButton: .destructive(Text("Delete")) {
                Task {
                    let success = await viewModel.deletePost()
                    if success {
                        router.pop()
                    }
                }
            },
            secondaryButton: .cancel()
        )
    }

    // MARK: - Edit Sheet

    private var editPostSheet: some View {
        NavigationView {
            Form {
                Section(header: Text("Post Details")) {
                    TextField("Title", text: $viewModel.titleInput)
                    TextEditor(text: $viewModel.bodyInput)
                        .frame(minHeight: 120)
                }
            }
            .navigationTitle("Edit Post")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        viewModel.isShowingEditSheet = false
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    if viewModel.isLoading {
                        ProgressView()
                    } else {
                        Button("Save") {
                            Task {
                                await viewModel.updatePost()
                            }
                        }
                        .font(.body.bold())
                        .foregroundColor(.indigo)
                    }
                }
            }
        }
    }
}
