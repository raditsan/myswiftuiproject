//
//  HomeView.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import SwiftUI

public struct HomeView: View {
    @StateObject var viewModel = HomeViewModel()
    @EnvironmentObject var router: AppRouter
    @AppStorage("app_language") var appLanguage: String = "en"

    public init() {
    }

    public var body: some View {
        ZStack {
            Color(UIColor.systemGroupedBackground)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Statistics Summary Header Card
                renderStatsCard

                // 2. Main Posts List
                if viewModel.isLoading && viewModel.posts.isEmpty {
                    Spacer()
                    ProgressView("Loading API Posts...")
                        .tint(.indigo)
                    Spacer()
                } else if viewModel.filteredPosts.isEmpty {
                    renderEmptyState
                } else {
                    renderPostList
                }
            }

            // 3. Floating Action Button (FAB) for Creating Post
            renderFloatingActionButton
        }
        .navigationTitle(Text("API CRUD Posts"))
        .searchable(text: $viewModel.searchText, prompt: "Search posts...")
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    router.navigate(to: .demo(.screenA))
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.uturn.backward.circle")
                        Text("Demo Pop")
                    }
                    .font(.footnote.bold())
                    .foregroundColor(.indigo)
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    router.navigate(to: .settings)
                }) {
                    Image(systemName: "gearshape")
                        .font(.body)
                        .foregroundColor(.indigo)
                }
            }
        }
        .environment(\.locale, Locale(identifier: appLanguage))
        .onLoad {
            Task {
                await viewModel.loadPosts()
            }
        }
        .refreshable {
            await viewModel.loadPosts(forceRefresh: true)
        }
        .sheet(isPresented: $viewModel.isShowingCreateSheet) {
            NavigationView {
                Form {
                    Section(header: Text("Post Information")) {
                        TextField("Title", text: $viewModel.titleInput)
                        TextEditor(text: $viewModel.bodyInput)
                            .frame(minHeight: 120)
                    }
                }
                .navigationTitle("New Post")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Cancel") {
                            router.showToast(.init(title: "Cancel", message: "Cancel Create Post", style: .warning))
                            viewModel.isShowingCreateSheet = false
                        }
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        if viewModel.isLoading {
                            ProgressView()
                        } else {
                            Button("Create") {
                                Task {
                                    await viewModel.createPost()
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
}

// MARK: - Extension Subviews
extension HomeView {

    private var renderStatsCard: some View {
        HStack(spacing: 16) {
            // Total posts stat
            VStack(alignment: .leading, spacing: 4) {
                Text("TOTAL POSTS")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.secondary)
                    .textCase(.uppercase)
                HStack {
                    Image(systemName: "paperplane.fill")
                        .foregroundColor(.indigo)
                    Text("\(viewModel.posts.count)")
                        .font(.title2)
                        .fontWeight(.bold)
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(UIColor.secondarySystemGroupedBackground))
            .cornerRadius(12)

            // Filtered posts stat
            VStack(alignment: .leading, spacing: 4) {
                Text("FILTERED")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.secondary)
                    .textCase(.uppercase)
                HStack {
                    Image(systemName: "line.3.horizontal.decrease.circle.fill")
                        .foregroundColor(.indigo)
                    Text("\(viewModel.filteredPosts.count)")
                        .font(.title2)
                        .fontWeight(.bold)
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(UIColor.secondarySystemGroupedBackground))
            .cornerRadius(12)
        }
        .padding(.horizontal)
        .padding(.top, 10)
        .padding(.bottom, 6)
    }

    private var renderEmptyState: some View {
        VStack {
            Spacer()
            if !viewModel.searchText.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "doc.text.magnifyingglass")
                        .font(.system(size: 56))
                        .foregroundColor(.secondary)
                    Text("No results found")
                        .font(.headline)
                    Text("No posts found matching '\(viewModel.searchText)'")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
            } else {
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(Color.indigo.opacity(0.1))
                            .frame(width: 120, height: 120)
                        Image(systemName: "paperplane")
                            .font(.system(size: 50, weight: .semibold))
                            .foregroundColor(.indigo)
                    }

                    Text("No API Posts")
                        .font(.title3)
                        .fontWeight(.bold)

                    Text("Pull down to refresh or create a new post using the FAB below.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)

                    Button(action: {
                        viewModel.titleInput = ""
                        viewModel.bodyInput = ""
                        viewModel.isShowingCreateSheet = true
                    }) {
                        HStack {
                            Image(systemName: "plus")
                            Text("Create a Post")
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Color.indigo)
                        .cornerRadius(24)
                        .shadow(color: Color.indigo.opacity(0.3), radius: 6, x: 0, y: 3)
                    }
                }
                .padding()
            }
            Spacer()
            Spacer()
        }
    }

    private var renderPostList: some View {
        List {
            ForEach(viewModel.filteredPosts) { post in
                Button(action: {
                    router.navigate(to: .postDetail(post))
                }) {
                    HStack(spacing: 14) {
                        // Left Thumbnail (RemoteImage)
                        RemoteImage(url: URL(string: "https://picsum.photos/id/\((post.id % 50) + 10)/100/100")) { image in
                            image
                                .resizable().scaledToFill()
                        } placeholder: {
                            ZStack {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.indigo.opacity(0.1))
                                Image(systemName: "doc.text.fill")
                                    .foregroundColor(.indigo)
                                    .font(.title3)
                            }
                        }
                        .frame(width: 48, height: 48)
                        .cornerRadius(10)
                        .clipped()

                        // Middle Metadata
                        VStack(alignment: .leading, spacing: 6) {
                            Text(post.title)
                               .font(.headline)
                               .foregroundColor(.primary)
                               .lineLimit(1)

                            Text(post.body)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .lineLimit(2)
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.caption.bold())
                            .foregroundColor(Color(UIColor.tertiaryLabel))
                    }
                    .padding(.vertical, 4)
                }
                .buttonStyle(.plain)
            }
            .onDelete(perform: viewModel.deletePost)
        }
        .listStyle(InsetGroupedListStyle())
    }

    private var renderFloatingActionButton: some View {
        VStack {
            Spacer()
            HStack {
                Spacer()
                Button(action: {
                    viewModel.titleInput = ""
                    viewModel.bodyInput = ""
                   viewModel.isShowingCreateSheet = true
//                     router.presentSheet(to: .sheet(.sheet1))
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "plus")
                            .font(.title3)
                        Text("New Post")
                            .fontWeight(.bold)
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 14)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [.indigo, .purple]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(30)
                    .shadow(color: Color.indigo.opacity(0.4), radius: 8, x: 0, y: 4)
                }
                .padding(.trailing, 24)
                .padding(.bottom, 24)
            }
        }
    }
}
