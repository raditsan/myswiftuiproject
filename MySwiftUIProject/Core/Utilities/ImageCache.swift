//
//  ImageCache.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import UIKit

public protocol ImageCache: Sendable {
    func image(for url: URL) -> UIImage?
    func insertImage(_ image: UIImage?, for url: URL)
    func removeImage(for url: URL)
    func clear()
}

public final class InMemoryImageCache: ImageCache, @unchecked Sendable {
    public static let shared: ImageCache = InMemoryImageCache()
    private let cache = NSCache<NSURL, UIImage>()
    
    public init(countLimit: Int = 100, totalCostLimit: Int = 50 * 1024 * 1024) { // Default limits: 100 images, 50MB
        cache.countLimit = countLimit
        cache.totalCostLimit = totalCostLimit
    }
    
    public func image(for url: URL) -> UIImage? {
        cache.object(forKey: url as NSURL)
    }
    
    public func insertImage(_ image: UIImage?, for url: URL) {
        guard let image = image else {
            removeImage(for: url)
            return
        }
        
        // Approximate bytes count: width * height * 4 bytes per pixel
        let cost = Int(image.size.width * image.size.height * 4)
        cache.setObject(image, forKey: url as NSURL, cost: cost)
    }
    
    public func removeImage(for url: URL) {
        cache.removeObject(forKey: url as NSURL)
    }
    
    public func clear() {
        cache.removeAllObjects()
    }
}
