public protocol ProductsRepository: Sendable {
    func fetchProducts(forceRefresh: Bool) async throws(ProductsRepositoryError) -> ProductsSnapshot
}

extension ProductsRepository {
    public func fetchProducts() async throws(ProductsRepositoryError) -> ProductsSnapshot {
        try await fetchProducts(forceRefresh: false)
    }
}
