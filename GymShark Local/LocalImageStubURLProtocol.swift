import Foundation
import SharedMocks
import UIKit

final class LocalImageStubURLProtocol: StubURLProtocol {
    private static let host = "cdn.shopify.com"
    private static let images: [Data] = (0..<5).map(makeImage)
    
    override class func stub(for url: URL) -> StubResponse? {
        guard url.host() == host else { return nil }
        let outcome = Int(url.hashValue.magnitude % UInt(images.count + 1))
        guard images.indices.contains(outcome) else {
            return StubResponse { throw URLError(.cannotLoadFromNetwork) }
        }
        let image = images[outcome]
        return StubResponse { image }
    }
    
    private static func makeImage(index: Int) -> Data {
        let size = CGSize(width: 600, height: 600)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).pngData { context in
            UIColor(white: 0.5 + 0.1 * CGFloat(index), alpha: 1).setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }
}
