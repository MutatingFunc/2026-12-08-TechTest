import ProductsServiceInterface
import ProductsServiceMocks
@testable import ProductsUI
import Synchronization
import Testing

@MainActor
struct HomeViewModelTests {
    private static func viewModel(
        purchases: Result<[Product], ProductsServiceError> = .success([TestProducts.speedLeggings]),
        suggestions: Result<[Product], ProductsServiceError> = .success([TestProducts.crewSocks]),
        displayName: String = ""
    ) -> HomeViewModel {
        let profile = UserProfile()
        profile.displayName = displayName
        return HomeViewModel(
            recentPurchasesService: MockRecentPurchasesService(result: purchases),
            suggestionsService: MockSuggestionsService(result: suggestions),
            profile: profile
        )
    }
    
    @Test func loadsPurchasesAndSuggestions() async {
        let viewModel = Self.viewModel()
        
        await viewModel.loadIfNeeded()
        
        #expect(viewModel.state == .loaded(HomeContent(purchases: [TestProducts.speedLeggings], suggestions: [TestProducts.crewSocks])))
    }
    
    @Test func basesSuggestionsOnThePurchases() async {
        let receivedPurchases = Mutex<[Product]>([])
        let viewModel = HomeViewModel(
            recentPurchasesService: MockRecentPurchasesService(result: .success([TestProducts.speedLeggings])),
            suggestionsService: MockSuggestionsService { purchases throws(ProductsServiceError) in
                receivedPurchases.withLock { $0 = purchases }
                return []
            },
            profile: UserProfile()
        )
        
        await viewModel.loadIfNeeded()
        
        #expect(receivedPurchases.withLock(\.self) == [TestProducts.speedLeggings])
    }
    
    @Test(arguments: [ProductsServiceError.offline, .unavailable])
    func showsPurchaseErrors(error: ProductsServiceError) async {
        let viewModel = Self.viewModel(purchases: .failure(error))
        
        await viewModel.loadIfNeeded()
        
        #expect(viewModel.state == .failed(error))
    }
    
    @Test(arguments: [ProductsServiceError.offline, .unavailable])
    func showsSuggestionErrors(error: ProductsServiceError) async {
        let viewModel = Self.viewModel(suggestions: .failure(error))
        
        await viewModel.loadIfNeeded()
        
        #expect(viewModel.state == .failed(error))
    }
    
    @Test func retriesAfterAFailure() async {
        let attempts = Mutex(0)
        let viewModel = HomeViewModel(
            recentPurchasesService: MockRecentPurchasesService { () throws(ProductsServiceError) in
                let attempt = attempts.withLock { $0 += 1; return $0 }
                guard attempt > 1 else { throw .unavailable }
                return []
            },
            suggestionsService: MockSuggestionsService(result: .success([])),
            profile: UserProfile()
        )
        await viewModel.loadIfNeeded()
        
        await viewModel.retry()
        
        #expect(viewModel.state == .loaded(HomeContent(purchases: [], suggestions: [])))
    }
    
    @Test(arguments: [
        ("", "Welcome"),
        ("   ", "Welcome"),
        ("Alex", "Welcome, Alex"),
        ("  Sam ", "Welcome, Sam"),
    ])
    func greetsTheUser(displayName: String, expected: String) {
        #expect(Self.viewModel(displayName: displayName).greeting == expected)
    }
    
    @Test func followsDisplayNameChanges() {
        let profile = UserProfile()
        let viewModel = HomeViewModel(
            recentPurchasesService: MockRecentPurchasesService(result: .success([])),
            suggestionsService: MockSuggestionsService(result: .success([])),
            profile: profile
        )
        
        profile.displayName = "Alex"
        
        #expect(viewModel.greeting == "Welcome, Alex")
    }
}
