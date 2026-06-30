//
//  PostDetailView.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import SwiftUI

public struct PostDetailView: View {
    @ObservedObject var viewModel: PostDetailViewModel
    @EnvironmentObject var router: AppRouter
    @State private var isShowingDeleteAlert = false
    
    public init(viewModel: PostDetailViewModel) {
        self.viewModel = viewModel
    }
    
    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header Area
                VStack(alignment: .leading, spacing: 8) {
                    Text("API CRUD Post #\(viewModel.post.id)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.indigo)
                        .textCase(.uppercase)
                    
                    Text(viewModel.post.title)
                        .font(.title2)
                        .fontWeight(.black)
                        .foregroundColor(.primary)
                }
                // Header Image
                RemoteImage(url: URL(string: "https://picsum.photos/id/\((viewModel.post.id % 50) + 10)/600/400")) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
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
                    Text(viewModel.post.body)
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
        .background(Color(UIColor.systemGroupedBackground).ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button(action: {
                    viewModel.titleInput = viewModel.post.title
                    viewModel.bodyInput = viewModel.post.body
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
            Alert(
                title: Text("Delete Post"),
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
        .sheet(isPresented: $viewModel.isShowingEditSheet) {
            NavigationStack {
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
                            .fontWeight(.bold)
                            .foregroundColor(.indigo)
                        }
                    }
                }
            }
        }
    }
}
