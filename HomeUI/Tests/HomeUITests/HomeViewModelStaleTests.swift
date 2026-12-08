@testable import HomeUI
import Foundation
import ProductsServiceInterface
import ProductsServiceMocks
import RecentPurchasesServiceMocks
import SharedUI
import SuggestionsServiceMocks
import Synchronization
import Testing

@MainActor
struct HomeViewModelStaleTests {
    private nonisolated static let fetchedAt = Date(timeIntervalSince1970: 1_700_000_000)
    
    private static func viewModel(productsService: (any ProductsService)?) -> HomeViewModel {
        HomeViewModel(
            recentPurchasesService: MockRecentPurchasesService(result: .success([])),
            suggestionsService: MockSuggestionsService(result: .success([])),
            profile: UserProfile(),
            productsService: productsService
        )
    }
    
    @Test func exposesStaleFetchDate() async {
        let loaded = LoadedProducts(products: [], fetchedAt: Self.fetchedAt, isStale: true)
        let viewModel = Self.viewModel(productsService: MockProductsService(loaded: loaded))
        
        await viewModel.loadIfNeeded()
        
        #expect(viewModel.isShowingStaleData)
        #expect(viewModel.staleFetchedAt == Self.fetchedAt)
    }
    
    @Test func isNotStaleWithoutAProductsService() async {
        let viewModel = Self.viewModel(productsService: nil)
        
        await viewModel.loadIfNeeded()
        
        #expect(viewModel.isShowingStaleData == false)
    }
    
    @Test func retryForcesRefreshAndClearsStaleFlag() async {
        let isStale = Mutex(true)
        let flags = Mutex<[Bool]>([])
        let service = MockProductsService { forceRefresh throws(ProductsServiceError) in
            flags.withLock { $0.append(forceRefresh) }
            return LoadedProducts(products: [], fetchedAt: Self.fetchedAt, isStale: isStale.withLock { $0 })
        }
        let viewModel = Self.viewModel(productsService: service)
        await viewModel.loadIfNeeded()
        isStale.withLock { $0 = false }
        
        await viewModel.retry()
        
        #expect(viewModel.isShowingStaleData == false)
        #expect(flags.withLock { $0 } == [false, true])
    }
}
