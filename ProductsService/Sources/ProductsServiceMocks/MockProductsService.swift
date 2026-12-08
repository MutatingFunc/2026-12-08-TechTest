#if DEBUG
import Foundation
import ProductsRepository
import ProductsRepositoryMocks
import ProductsService
import ProductsServiceInterface
import SharedMocks

public struct MockProductsService: ProductsService {
    private let fetch: @Sendable () async throws(ProductsServiceError) -> [Product]
    
    public init(fetch: @escaping @Sendable () async throws(ProductsServiceError) -> [Product]) {
        self.fetch = fetch
    }
    
    public init(result: Result<[Product], ProductsServiceError>) {
        self.init { () throws(ProductsServiceError) in try result.get() }
    }
    
    public func fetchProducts() async throws(ProductsServiceError) -> [Product] {
        try await fetch()
    }
}

extension MockProductsService {
    public static var fixture: MockProductsService {
        let repository = ProductsRepositoryImplementation(session: .mock(stubbing: [ProductsStubURLProtocol.self]))
        let service = ProductsServiceImplementation(repository: repository)
        return MockProductsService { () throws(ProductsServiceError) in try await service.fetchProducts() }
    }
}
#endif
