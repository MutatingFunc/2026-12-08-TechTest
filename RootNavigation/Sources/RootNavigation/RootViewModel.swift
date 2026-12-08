import HomeUI
import Observation
import ProductsServiceInterface
import ProductsUI
import RecentPurchasesServiceInterface
import SettingsUI
import SharedUI
import SuggestionsServiceInterface

@MainActor
@Observable
public final class RootViewModel {
    public var selectedTab: AppTab = .home
    public let home: HomeViewModel
    public let products: ProductsViewModel
    public let settings: SettingsViewModel
    
    public init(
        productsService: any ProductsService,
        recentPurchasesService: any RecentPurchasesService,
        suggestionsService: any SuggestionsService
    ) {
        let profile = UserProfile()
        home = HomeViewModel(
            recentPurchasesService: recentPurchasesService,
            suggestionsService: suggestionsService,
            profile: profile,
            productsService: productsService
        )
        products = ProductsViewModel(service: productsService)
        settings = SettingsViewModel(profile: profile)
    }
    
    public func select(_ tab: AppTab) {
        selectedTab = tab
    }
    
    public func focusSearch() {
        selectedTab = .products
        products.isSearchPresented = true
    }
    
    public func restoreTab(from rawValue: String) {
        selectedTab = AppTab(rawValue: rawValue) ?? .home
    }
}
