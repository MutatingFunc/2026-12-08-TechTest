#if DEBUG
import ProductsService
import ProductsServiceInterface

public struct MockRecentPurchasesService: RecentPurchasesService {
    private let fetch: @Sendable () async throws(ProductsServiceError) -> [Product]
    
    public init(fetch: @escaping @Sendable () async throws(ProductsServiceError) -> [Product]) {
        self.fetch = fetch
    }
    
    public init(result: Result<[Product], ProductsServiceError>) {
        self.init { () throws(ProductsServiceError) in try result.get() }
    }
    
    public func fetchRecentPurchases() async throws(ProductsServiceError) -> [Product] {
        try await fetch()
    }
}

extension MockRecentPurchasesService {
    public static var fixture: MockRecentPurchasesService {
        let service = RecentPurchasesServiceImplementation(productsService: MockProductsService.fixture)
        return MockRecentPurchasesService { () throws(ProductsServiceError) in try await service.fetchRecentPurchases() }
    }
}
#endif
