#if DEBUG
import Foundation
import ProductsServiceInterface

public struct MockProductsService: ProductsService {
    private let load: @Sendable (Bool) async throws(ProductsServiceError) -> LoadedProducts
    
    public init(load: @escaping @Sendable (_ forceRefresh: Bool) async throws(ProductsServiceError) -> LoadedProducts) {
        self.load = load
    }
    
    public init(fetch: @escaping @Sendable () async throws(ProductsServiceError) -> [Product]) {
        self.init { _ throws(ProductsServiceError) in
            LoadedProducts(products: try await fetch(), fetchedAt: .distantPast)
        }
    }
    
    public init(result: Result<[Product], ProductsServiceError>) {
        self.init { () throws(ProductsServiceError) in try result.get() }
    }
    
    public init(loaded: LoadedProducts) {
        self.init { _ throws(ProductsServiceError) in loaded }
    }
    
    public func loadProducts(forceRefresh: Bool) async throws(ProductsServiceError) -> LoadedProducts {
        try await load(forceRefresh)
    }
}
#endif
