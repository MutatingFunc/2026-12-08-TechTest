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
        let repository = ProductsRepositoryImplementation(session: .mock(stubbing: [ProductsStubURLProtocol.self]))
        let service = ProductsServiceImplementation(repository: repository)
        return MockProductsService { () throws(ProductsServiceError) in try await service.fetchProducts() }
    }
}
#endif
