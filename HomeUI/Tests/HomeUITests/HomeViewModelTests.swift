@testable import HomeUI
import ProductsServiceInterface
import ProductsUIComponents
import RecentPurchasesServiceMocks
import SharedUI
import SuggestionsServiceMocks
import Synchronization
import Testing

@MainActor
struct HomeViewModelTests {
    private static let leggings = Product(id: 1, title: "Speed Leggings", isInStock: true)
    private static let socks = Product(id: 2, title: "Crew Socks", isInStock: true)
    
    private static func viewModel(
        purchases: Result<[Product], ProductsServiceError> = .success([leggings]),
        suggestions: Result<[Product], ProductsServiceError> = .success([socks]),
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
        
        #expect(viewModel.recentPurchases.state == .loaded([Self.leggings]))
        #expect(viewModel.suggestions.state == .loaded([Self.socks]))
    }
    
    @Test func basesSuggestionsOnThePurchases() async {
        let receivedPurchases = Mutex<[Product]>([])
        let viewModel = HomeViewModel(
            recentPurchasesService: MockRecentPurchasesService(result: .success([Self.leggings])),
            suggestionsService: MockSuggestionsService { purchases throws(ProductsServiceError) in
                receivedPurchases.withLock { $0 = purchases }
                return []
            },
            profile: UserProfile()
        )
        
        await viewModel.loadIfNeeded()
        
        #expect(receivedPurchases.withLock(\.self) == [Self.leggings])
    }
    
    @Test(arguments: [ProductsServiceError.offline, .unavailable])
    func stillSuggestsWhenPurchasesFail(error: ProductsServiceError) async {
        let viewModel = Self.viewModel(purchases: .failure(error))
        
        await viewModel.loadIfNeeded()
        
        #expect(viewModel.recentPurchases.state == .failed(error))
        #expect(viewModel.suggestions.state == .loaded([Self.socks]))
    }
    
    @Test func suggestsFromNoPurchasesWhenPurchasesFail() async {
        let receivedPurchases = Mutex<[Product]?>(nil)
        let viewModel = HomeViewModel(
            recentPurchasesService: MockRecentPurchasesService(result: .failure(.offline)),
            suggestionsService: MockSuggestionsService { purchases throws(ProductsServiceError) in
                receivedPurchases.withLock { $0 = purchases }
                return []
            },
            profile: UserProfile()
        )
        
        await viewModel.loadIfNeeded()
        
        #expect(receivedPurchases.withLock(\.self) == [])
    }
    
    @Test func reportsEmptySectionsWhenNothingIsReturned() async {
        let viewModel = Self.viewModel(purchases: .success([]), suggestions: .success([]))
        
        await viewModel.loadIfNeeded()
        
        #expect(viewModel.recentPurchases.state == .loaded([]))
        #expect(viewModel.suggestions.state == .loaded([]))
    }
    
    @Test(arguments: [ProductsServiceError.offline, .unavailable])
    func showsSuggestionErrors(error: ProductsServiceError) async {
        let viewModel = Self.viewModel(suggestions: .failure(error))
        
        await viewModel.loadIfNeeded()
        
        #expect(viewModel.recentPurchases.state == .loaded([Self.leggings]))
        #expect(viewModel.suggestions.state == .failed(error))
    }
    
    @Test func loadsOnlyOnceIfNeeded() async {
        let attempts = Mutex(0)
        let viewModel = HomeViewModel(
            recentPurchasesService: MockRecentPurchasesService { () throws(ProductsServiceError) in
                attempts.withLock { $0 += 1 }
                return []
            },
            suggestionsService: MockSuggestionsService(result: .success([])),
            profile: UserProfile()
        )
        
        await viewModel.loadIfNeeded()
        await viewModel.loadIfNeeded()
        
        #expect(attempts.withLock(\.self) == 1)
    }
    
    @Test func reloadsBothSectionsOnRetry() async {
        let leggings = Self.leggings
        let attempts = Mutex(0)
        let viewModel = HomeViewModel(
            recentPurchasesService: MockRecentPurchasesService { () throws(ProductsServiceError) in
                let attempt = attempts.withLock { $0 += 1; return $0 }
                guard attempt > 1 else { throw .unavailable }
                return [leggings]
            },
            suggestionsService: MockSuggestionsService { purchases throws(ProductsServiceError) in purchases },
            profile: UserProfile()
        )
        await viewModel.loadIfNeeded()
        
        await viewModel.retry()
        
        #expect(viewModel.recentPurchases.state == .loaded([Self.leggings]))
        #expect(viewModel.suggestions.state == .loaded([Self.leggings]))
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
