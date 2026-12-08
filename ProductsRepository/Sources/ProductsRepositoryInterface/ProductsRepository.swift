public protocol ProductsRepository: Sendable {
    func fetchProducts() async throws(ProductsRepositoryError) -> [ProductResponse]
}
