import Foundation
import ProductsRepository
import ProductsService
import ProductsServiceInterface
import RecentPurchasesService
import RecentPurchasesServiceInterface
import SuggestionsService
import SuggestionsServiceInterface

struct LiveDependencies: AppDependencies {
    var productsService: any ProductsService
    var recentPurchasesService: any RecentPurchasesService
    var suggestionsService: any SuggestionsService
    var imageSession = URLSession.shared
        
    init() {
        productsService = ProductsServiceImplementation(
            repository: ProductsRepositoryImplementation(
                session: .shared,
                store: (try? .persistent()) ?? .inMemory()
            )
        )
        recentPurchasesService = RecentPurchasesServiceImplementation(productsService: productsService)
        suggestionsService = SuggestionsServiceImplementation(productsService: productsService)
    }
}
