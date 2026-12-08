import Foundation
import ProductsServiceInterface
import SuggestionsServiceInterface

public struct SuggestionsServiceImplementation: SuggestionsService {
    static let suggestionCount = 5

    private let productsService: any ProductsService

    public init(productsService: any ProductsService) {
        self.productsService = productsService
    }

    public func fetchSuggestions(basedOn purchases: [Product]) async throws(ProductsServiceError) -> [Product] {
        let products = try await productsService.fetchProducts()
        let purchasedIDs = Set(purchases.map(\.id))
        let candidates = products.filter { $0.isInStock && !purchasedIDs.contains($0.id) }
        let scorer = SuggestionScorer(corpus: products, purchases: purchases)
        return Array(scorer.ranked(candidates).prefix(Self.suggestionCount))
    }
}
