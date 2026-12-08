@testable import ProductsUI
import Foundation
import ProductsServiceInterface
import ProductsServiceMocks
import Synchronization
import Testing

@MainActor
struct ProductsViewModelStaleTests {
    private nonisolated static let fetchedAt = Date(timeIntervalSince1970: 1_700_000_000)
    
    @Test func exposesStaleFetchDateWhenServedFromStaleCache() async {
        let loaded = LoadedProducts(products: [], fetchedAt: Self.fetchedAt, isStale: true)
        let viewModel = ProductsViewModel(service: MockProductsService(loaded: loaded))
        
        await viewModel.loadIfNeeded()
        
        #expect(viewModel.isShowingStaleData)
        #expect(viewModel.staleFetchedAt == Self.fetchedAt)
    }
    
    @Test func isNotStaleForFreshProducts() async {
        let viewModel = ProductsViewModel(service: MockProductsService(result: .success([])))
        
        await viewModel.loadIfNeeded()
        
        #expect(viewModel.isShowingStaleData == false)
    }
    
    @Test func clearsStaleFlagWhenRefreshSucceeds() async {
        let isStale = Mutex(true)
        let service = MockProductsService { _ throws(ProductsServiceError) in
            LoadedProducts(products: [], fetchedAt: Self.fetchedAt, isStale: isStale.withLock { $0 })
        }
        let viewModel = ProductsViewModel(service: service)
        await viewModel.loadIfNeeded()
        isStale.withLock { $0 = false }
        
        await viewModel.retryStale()
        
        #expect(viewModel.isShowingStaleData == false)
    }
    
    @Test func refreshAndRetryForceReload() async {
        let flags = Mutex<[Bool]>([])
        let service = MockProductsService { forceRefresh throws(ProductsServiceError) in
            flags.withLock { $0.append(forceRefresh) }
            return LoadedProducts(products: [], fetchedAt: Self.fetchedAt)
        }
        let viewModel = ProductsViewModel(service: service)
        
        await viewModel.loadIfNeeded()
        await viewModel.refresh()
        await viewModel.retry()
        
        #expect(flags.withLock { $0 } == [false, true, true])
    }
}
