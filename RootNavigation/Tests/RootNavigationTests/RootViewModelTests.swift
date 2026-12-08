import ProductsServiceMocks
import RecentPurchasesServiceMocks
@testable import RootNavigation
import SuggestionsServiceMocks
import Testing

@MainActor
struct RootViewModelTests {
    private static func viewModel() -> RootViewModel {
        RootViewModel(
            productsService: MockProductsService(result: .success([])),
            recentPurchasesService: MockRecentPurchasesService(result: .success([])),
            suggestionsService: MockSuggestionsService(result: .success([]))
        )
    }
    
    @Test func startsOnHome() {
        #expect(Self.viewModel().selectedTab == .home)
    }
    
    @Test(arguments: AppTab.allCases)
    func selectsTabs(tab: AppTab) {
        let viewModel = Self.viewModel()
        
        viewModel.select(tab)
        
        #expect(viewModel.selectedTab == tab)
    }
    
    @Test func focusesProductSearch() {
        let viewModel = Self.viewModel()
        
        viewModel.focusSearch()
        
        #expect(viewModel.selectedTab == .products)
        #expect(viewModel.products.isSearchPresented)
    }
    
    @Test(arguments: [("products", AppTab.products), ("settings", .settings), ("unknown", .home)])
    func restoresAPersistedTab(rawValue: String, expected: AppTab) {
        let viewModel = Self.viewModel()
        
        viewModel.restoreTab(from: rawValue)
        
        #expect(viewModel.selectedTab == expected)
    }
    
    @Test func mapsEachTabToADistinctShortcut() {
        let shortcuts = AppTab.allCases.map(\.keyboardShortcut.character)
        
        #expect(Set(shortcuts).count == AppTab.allCases.count)
    }
    
    @Test func sharesTheProfileBetweenHomeAndSettings() {
        let viewModel = Self.viewModel()
        
        viewModel.settings.profile.displayName = "Alex"
        
        #expect(viewModel.home.greeting == "Welcome, Alex")
    }
}
