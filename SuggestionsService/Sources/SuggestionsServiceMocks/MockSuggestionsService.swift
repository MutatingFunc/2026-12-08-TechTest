#if DEBUG
import ProductsServiceInterface
import SuggestionsServiceInterface

public struct MockSuggestionsService: SuggestionsService {
    private let fetch: @Sendable ([Product]) async throws(ProductsServiceError) -> [Product]

    public init(fetch: @escaping @Sendable ([Product]) async throws(ProductsServiceError) -> [Product]) {
        self.fetch = fetch
    }

    public init(result: Result<[Product], ProductsServiceError>) {
        self.init { _ throws(ProductsServiceError) in try result.get() }
    }

    public func fetchSuggestions(basedOn purchases: [Product]) async throws(ProductsServiceError) -> [Product] {
        try await fetch(purchases)
    }
}
#endif
