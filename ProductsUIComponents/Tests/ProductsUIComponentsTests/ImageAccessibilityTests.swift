import Foundation
@testable import ProductsUIComponents
import Shared
import Testing

struct ImageAccessibilityTests {
    private static let url = URL(string: "https://cdn.test/front.jpg")!
    
    @Test func labelsImagesWithAltText() {
        let accessibility = ImageAccessibility(ImageReference(url: Self.url, altText: "Model wearing navy leggings"))
        
        #expect(accessibility.label == "Model wearing navy leggings")
        #expect(!accessibility.isHidden)
    }
    
    @Test func hidesImagesWithoutAltText() {
        let accessibility = ImageAccessibility(ImageReference(url: Self.url))
        
        #expect(accessibility.label == nil)
        #expect(accessibility.isHidden)
    }
    
    @Test func hidesPlaceholders() {
        #expect(ImageAccessibility(nil).isHidden)
    }
    
    @Test func previewFixturesCoverTheLabelledPath() {
        #expect(!ImageAccessibility(PreviewFixtures.product.featuredImage).isHidden)
    }
}
