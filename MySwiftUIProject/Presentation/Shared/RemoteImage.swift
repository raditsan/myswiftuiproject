//
//  RemoteImage.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import SwiftUI

/// Represent the load phase of a remote image.
public enum RemoteImagePhase {
    /// No image is loaded.
    case empty
    
    /// An image was successfully loaded.
    case success(Image)
    
    /// An image failed to load with an error.
    case failure(Error)
}

/// A view that asynchronously loads and displays an image from a remote URL.
/// It uses modern Swift concurrency and supports in-memory caching.
public struct RemoteImage<Content: View>: View {
    private let url: URL?
    private let content: (RemoteImagePhase) -> Content
    
    private var cache: ImageCache = InMemoryImageCache.shared
    @State private var phase: RemoteImagePhase = .empty
    
    /// Creates a remote image view that loads an image from a URL and passes the load phase to a closure.
    ///
    /// - Parameters:
    ///   - url: The URL of the image to display.
    ///   - content: A closure that takes the current image loading phase and returns a view.
    public init(
        url: URL?,
        @ViewBuilder content: @escaping (RemoteImagePhase) -> Content
    ) {
        self.url = url
        self.content = content
    }
    
    public var body: some View {
        content(phase)
            .task(id: url) {
                await loadImage()
            }
    }
    
    private func loadImage() async {
        guard let url = url else {
            phase = .empty
            return
        }
        
        // 1. Check in-memory cache
        if let cachedImage = cache.image(for: url) {
            phase = .success(Image(uiImage: cachedImage))
            return
        }
        
        // 2. Set phase to empty before loading
        phase = .empty
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            // Validate HTTP response
            if let httpResponse = response as? HTTPURLResponse,
               !(200...299).contains(httpResponse.statusCode) {
                throw URLError(.badServerResponse)
            }
            
            guard let uiImage = UIImage(data: data) else {
                throw URLError(.cannotDecodeContentData)
            }
            
            // 3. Cache the downloaded image
            cache.insertImage(uiImage, for: url)
            
            // 4. Update the state
            phase = .success(Image(uiImage: uiImage))
        } catch {
            // Task cancellation is handled automatically by SwiftUI/Swift Concurrency.
            // If the task was cancelled, we must not update the UI phase.
            if !Task.isCancelled {
                phase = .failure(error)
            }
        }
    }
}

// MARK: - Convenience Initializers

extension RemoteImage {
    /// Creates a remote image view that displays the image or a placeholder until the download completes.
    ///
    /// - Parameters:
    ///   - url: The URL of the image to display.
    ///   - content: A closure that takes the loaded image and returns the view to display.
    ///   - placeholder: A closure that returns the view to display while the image is loading or if it fails.
    public init<I: View, P: View>(
        url: URL?,
        @ViewBuilder content: @escaping (Image) -> I,
        @ViewBuilder placeholder: @escaping () -> P
    ) where Content == _ConditionalContent<I, P> {
        self.init(url: url) { phase in
            switch phase {
            case .success(let image):
                content(image)
            case .empty, .failure:
                placeholder()
            }
        }
    }
    
    /// Creates a remote image view that displays the image or a default system placeholder if the download is in progress or fails.
    ///
    /// - Parameter url: The URL of the image to display.
    public init(url: URL?) where Content == AnyView {
        self.init(url: url) { phase in
            switch phase {
            case .success(let image):
                return AnyView(image)
            case .empty, .failure:
                return AnyView(
                    Color.systemGray6
                        .overlay(
                            Image(systemName: "photo")
                                .foregroundColor(.secondary)
                        )
                )
            }
        }
    }
}
