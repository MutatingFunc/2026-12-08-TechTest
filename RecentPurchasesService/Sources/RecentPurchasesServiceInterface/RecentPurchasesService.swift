import ProductsServiceInterface

public protocol RecentPurchasesService: Sendable {
    func fetchRecentPurchases() async throws(ProductsServiceError) -> [Product]
}
