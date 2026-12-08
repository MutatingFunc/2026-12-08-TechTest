import Foundation
import ProductsRepository
import ProductsRepositoryMocks
import ProductsService
import ProductsServiceInterface
import RecentPurchasesService
import RecentPurchasesServiceInterface
import SuggestionsService
import SuggestionsServiceInterface
import SharedMocks

struct LocalDependencies: AppDependencies {
    var productsService: any ProductsService
    var recentPurchasesService: any RecentPurchasesService
    var suggestionsService: any SuggestionsService
    var imageSession = URLSession.mock(stubbing: [LocalImageStubURLProtocol.self])
    
    init() {
        productsService = ProductsServiceImplementation(
            repository: ProductsRepositoryImplementation(
                session: .mock(stubbing: [ProductsStubURLProtocol.self]),
                store: .inMemory()
            )
        )
        recentPurchasesService = RecentPurchasesServiceImplementation(productsService: productsService)
        suggestionsService = SuggestionsServiceImplementation(productsService: productsService)
    }
}
