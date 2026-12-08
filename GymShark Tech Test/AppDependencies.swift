import Foundation
import ProductsServiceInterface

protocol AppDependencies {
    var productsService: any ProductsService { get }
    var recentPurchasesService: any RecentPurchasesService { get }
    var suggestionsService: any SuggestionsService { get }
    var imageSession: URLSession { get }
}
