import ProductsServiceInterface

public protocol SuggestionsService: Sendable {
    func fetchSuggestions(basedOn purchases: [Product]) async throws(ProductsServiceError) -> [Product]
}
