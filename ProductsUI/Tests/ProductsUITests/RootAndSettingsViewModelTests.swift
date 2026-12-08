import ProductsServiceInterface
import ProductsServiceMocks
@testable import ProductsUI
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
    
    @Test func sharesTheProfileBetweenHomeAndSettings() {
        let viewModel = Self.viewModel()
        
        viewModel.settings.profile.displayName = "Alex"
        
        #expect(viewModel.home.greeting == "Welcome, Alex")
    }
}

@MainActor
struct SettingsViewModelTests {
    @Test(arguments: [
        ("1.0", "7", "1.0 (7)"),
        ("2.1", nil, "2.1"),
        (nil, nil, "Unknown"),
    ] as [(String?, String?, String)])
    func describesTheVersion(version: String?, build: String?, expected: String) {
        let viewModel = SettingsViewModel(profile: UserProfile(), version: version, build: build)
        
        #expect(viewModel.versionText == expected)
    }
    
    @Test func readsTheVersionFromABundleDictionary() {
        let viewModel = SettingsViewModel(
            profile: UserProfile(),
            infoDictionary: ["CFBundleShortVersionString": "1.0", "CFBundleVersion": "3"]
        )
        
        #expect(viewModel.versionText == "1.0 (3)")
    }
}

struct ProductsServiceErrorPresentationTests {
    @Test func distinguishesOfflineFromUnavailable() {
        let offline = ErrorPresentation(ProductsServiceError.offline)
        let unavailable = ErrorPresentation(ProductsServiceError.unavailable)
        
        #expect(offline.title == "You're Offline")
        #expect(offline.systemImage == "wifi.slash")
        #expect(unavailable.title == "Products Unavailable")
        #expect(unavailable.systemImage == "exclamationmark.triangle")
    }
}
