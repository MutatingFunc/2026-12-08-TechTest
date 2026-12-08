public protocol ProductsService: Sendable {
    func loadProducts(forceRefresh: Bool) async throws(ProductsServiceError) -> LoadedProducts
}

extension ProductsService {
    public func fetchProducts() async throws(ProductsServiceError) -> [Product] {
        try await loadProducts(forceRefresh: false).products
    }
}
