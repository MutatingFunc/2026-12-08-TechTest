import Foundation
import SwiftUI
import UIKit

public struct ProductImageLoader: Sendable {
    var session: URLSession
    
    public init(session: URLSession) {
        self.session = session
    }
    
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
    @Entry public var productImageLoader = ProductImageLoader(session: .shared)
}
