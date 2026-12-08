import Foundation
import ProductsRepository
import ProductsRepositoryMocks
import ProductsService
import ProductsServiceInterface
import SharedMocks

struct LocalDependencies: AppDependencies {
    private static let imageStubRegistration: () = {
        URLProtocol.registerClass(LocalImageStubURLProtocol.self)
    }()
    
    var productsService: any ProductsService
    
    init() {
        Self.imageStubRegistration
        productsService = ProductsServiceImplementation(
            repository: ProductsRepositoryImplementation(session: .mock(stubbing: [ProductsStubURLProtocol.self]))
        )
    }
}
