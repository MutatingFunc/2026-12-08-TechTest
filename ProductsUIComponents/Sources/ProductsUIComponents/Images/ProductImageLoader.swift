import Foundation
import SwiftUI
import UIKit

public struct ProductImageLoader: Sendable {
    var session: URLSession
    
    public init(session: URLSession) {
        self.session = session
    }
    
    public static let cachingSession: URLSession = {
        let configuration = URLSessionConfiguration.default
        configuration.urlCache = URLCache(memoryCapacity: 32 * 1024 * 1024, diskCapacity: 128 * 1024 * 1024)
        return URLSession(configuration: configuration)
    }()
    
    @concurrent
    func image(at url: URL?) async -> UIImage? {
        guard let url else { return nil }
        let request = URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad)
        if let cached = session.configuration.urlCache?.cachedResponse(for: request), let image = UIImage(data: cached.data) {
            return image
        }
        do {
            let (data, response) = try await session.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse, (200..<300).contains(httpResponse.statusCode), let image = UIImage(data: data) else {
                return nil
            }
            session.configuration.urlCache?.storeCachedResponse(CachedURLResponse(response: httpResponse, data: data), for: request)
            return image
        } catch {
            return nil
        }
    }
}

extension EnvironmentValues {
    @Entry public var productImageLoader = ProductImageLoader(session: ProductImageLoader.cachingSession)
}
