import Foundation
import ProductsRepository
import ProductsService
import ProductsServiceInterface

struct LiveDependencies: AppDependencies {
    var productsService: any ProductsService = ProductsServiceImplementation(
        repository: ProductsRepositoryImplementation(session: .shared)
    )
}
