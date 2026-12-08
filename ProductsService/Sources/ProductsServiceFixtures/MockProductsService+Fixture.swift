#if DEBUG
import Foundation
import ProductsRepository
import ProductsRepositoryMocks
import ProductsService
import ProductsServiceInterface
import ProductsServiceMocks
import SharedMocks

extension MockProductsService {
    public static var fixture: MockProductsService {
        let repository = ProductsRepositoryImplementation(
            session: .mock(stubbing: [ProductsStubURLProtocol.self]),
            store: .inMemory()
        )
        let service = ProductsServiceImplementation(repository: repository)
        return MockProductsService { forceRefresh throws(ProductsServiceError) in
            try await service.loadProducts(forceRefresh: forceRefresh)
        }
    }
}
#endif
