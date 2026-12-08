#if DEBUG
import Foundation
import ProductsServiceInterface
import ProductsServiceMocks
import Shared
import SwiftUI

@MainActor
enum PreviewFixtures {
    static func rootViewModel() -> RootViewModel {
        RootViewModel(
            productsService: MockProductsService.fixture,
            recentPurchasesService: MockRecentPurchasesService.fixture,
            suggestionsService: MockSuggestionsService.fixture
        )
    }
    
    static let product = Product(
        id: 1,
        title: "Speed Leggings",
        description: AttributedString("Your go-to leggings for every run, with sweat-wicking fabric and a secure pocket."),
        type: "Womens Leggings",
        colourName: "Court Blue/White",
        colours: [.blue, .white],
        baseColourNames: ["blue", "white"],
        price: Price(amount: 50, currencyCode: "GBP"),
        isInStock: true,
        labels: [.goingFast, .new],
        sizes: [
            ProductSize(name: "xs", isInStock: true),
            ProductSize(name: "s", isInStock: false),
            ProductSize(name: "m", isInStock: true),
            ProductSize(name: "l", isInStock: true),
        ]
    )
}
#endif
