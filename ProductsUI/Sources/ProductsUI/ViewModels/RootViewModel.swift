import Observation
import ProductsServiceInterface

@MainActor
@Observable
final class RootViewModel {
    var selectedTab: AppTab = .home
    let home: HomeViewModel
    let products: ProductsViewModel
    let settings: SettingsViewModel
    
    init(
        productsService: any ProductsService,
        recentPurchasesService: any RecentPurchasesService,
        suggestionsService: any SuggestionsService
    ) {
        let profile = UserProfile()
        home = HomeViewModel(
            recentPurchasesService: recentPurchasesService,
            suggestionsService: suggestionsService,
            profile: profile
        )
        products = ProductsViewModel(service: productsService)
        settings = SettingsViewModel(profile: profile)
    }
    
    func select(_ tab: AppTab) {
        selectedTab = tab
    }
    
    func focusSearch() {
        selectedTab = .products
        products.isSearchPresented = true
    }
    
    func restoreTab(from rawValue: String) {
        selectedTab = AppTab(rawValue: rawValue) ?? .home
    }
}
