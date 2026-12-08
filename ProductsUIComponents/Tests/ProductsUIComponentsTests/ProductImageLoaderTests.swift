import Foundation
@testable import ProductsUIComponents
import SharedMocks
import Testing
import UIKit

final class ImageTestStub: StubURLProtocol {
    static let imageURL = URL(string: "https://images.test/valid.png")!
    static let notFoundURL = URL(string: "https://images.test/missing.png")!
    static let notAnImageURL = URL(string: "https://images.test/text.png")!
    static let offlineURL = URL(string: "https://images.test/offline.png")!
    
    override class func stub(for url: URL) -> StubResponse? {
        switch url {
        case imageURL:
            let format = UIGraphicsImageRendererFormat()
            format.scale = 1
            let png = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2), format: format).pngData { context in
                UIColor.gray.setFill()
                context.fill(CGRect(x: 0, y: 0, width: 2, height: 2))
            }
            return StubResponse { png }
        case notFoundURL:
            return StubResponse(statusCode: 404) { Data() }
        case notAnImageURL:
            return StubResponse { Data("not an image".utf8) }
        case offlineURL:
            return StubResponse { throw URLError(.notConnectedToInternet) }
        case _:
            return nil
        }
    }
}

struct ProductImageLoaderTests {
    private let loader = ProductImageLoader(session: .mock(stubbing: [ImageTestStub.self]))
    
    @Test func loadsImages() async {
        let image = await loader.image(at: ImageTestStub.imageURL)
        
        #expect(image?.size == CGSize(width: 2, height: 2))
    }
    
    @Test(arguments: [ImageTestStub.notFoundURL, ImageTestStub.notAnImageURL, ImageTestStub.offlineURL])
    func failsForUnusableResponses(url: URL) async {
        #expect(await loader.image(at: url) == nil)
    }
    
    @Test func failsWithoutAURL() async {
        #expect(await loader.image(at: nil) == nil)
    }
}
