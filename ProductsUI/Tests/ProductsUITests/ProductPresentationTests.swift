import Foundation
import ProductsServiceInterface
@testable import ProductsUI
import Shared
import Testing

struct ProductPresentationTests {
    private static let locale = Locale(identifier: "en_GB")
    
    @Test func describesAProductForAccessibility() {
        let presentation = ProductPresentation(product: TestProducts.speedLeggings, locale: Self.locale)
        
        #expect(presentation.accessibilityLabel == "Speed Leggings, £50.00, Navy, In stock, Going Fast")
    }
    
    @Test func describesMissingDetailsForAccessibility() {
        let presentation = ProductPresentation(product: Product(id: 1, title: "Socks", isInStock: false), locale: Self.locale)
        
        #expect(presentation.accessibilityLabel == "Socks, Out of stock")
    }
    
    @Test func formatsThePrice() {
        #expect(ProductPresentation(product: TestProducts.studioShorts, locale: Self.locale).priceText == "£30.00")
        #expect(ProductPresentation(product: TestProducts.crewSocks, locale: Self.locale).priceText == nil)
    }
    
    @Test(arguments: [
        (ProductLabel.goingFast, "Going Fast"),
        (.limitedEdition, "Limited Edition"),
        (.recycledPolyester, "Recycled Polyester"),
        (ProductLabel(rawValue: "new"), "New"),
    ])
    func namesLabels(label: ProductLabel, expected: String) {
        #expect(ProductPresentation.displayName(for: label) == expected)
    }
    
    @Test(arguments: [("navy", "Navy"), ("fluo", "Fluo")])
    func namesBaseColours(colour: String, expected: String) {
        #expect(ProductPresentation.displayName(forColour: colour) == expected)
    }
}
