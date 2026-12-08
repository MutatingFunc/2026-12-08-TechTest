import Foundation
import SwiftUI
import UIKit

struct ProductImageLoader: Sendable {
    var session: URLSession
    
    @concurrent
    func image(at url: URL?) async -> UIImage? {
        guard let url else { return nil }
        do {
            let (data, response) = try await session.data(from: url)
            guard let httpResponse = response as? HTTPURLResponse, (200..<300).contains(httpResponse.statusCode) else {
                return nil
            }
            return UIImage(data: data)
        } catch {
            return nil
        }
    }
}

extension EnvironmentValues {
    @Entry var productImageLoader = ProductImageLoader(session: .shared)
}
