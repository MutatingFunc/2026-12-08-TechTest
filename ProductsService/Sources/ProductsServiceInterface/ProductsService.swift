public protocol ProductsService: Sendable {
    func fetchProducts() async throws(ProductsServiceError) -> [Product]
}
