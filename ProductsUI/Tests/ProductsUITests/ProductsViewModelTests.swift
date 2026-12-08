import Foundation
import ProductsServiceInterface
import ProductsServiceMocks
@testable import ProductsUI
import ProductsUIComponents
import Synchronization
import Testing

@MainActor
struct ProductsViewModelTests {
    private static func loadedViewModel(_ products: [Product] = TestProducts.all) async -> ProductsViewModel {
        let viewModel = ProductsViewModel(service: MockProductsService(result: .success(products)))
        await viewModel.loadIfNeeded()
        return viewModel
    }
    
    @Test func startsIdle() {
        let viewModel = ProductsViewModel(service: MockProductsService(result: .success([])))
        
        #expect(viewModel.state == .idle)
    }
    
    @Test func loadsProducts() async {
        let viewModel = await Self.loadedViewModel()
        
        #expect(viewModel.state == .loaded(TestProducts.all))
        #expect(viewModel.visibleProducts == TestProducts.all)
    }
    
    @Test func loadsOnlyOnceWhenAlreadyLoaded() async {
        let fetchCount = Mutex(0)
        let service = MockProductsService { () throws(ProductsServiceError) in
            fetchCount.withLock { $0 += 1 }
            return TestProducts.all
        }
        let viewModel = ProductsViewModel(service: service)
        
        await viewModel.loadIfNeeded()
        await viewModel.loadIfNeeded()
        
        #expect(fetchCount.withLock(\.self) == 1)
    }
    
    @Test(arguments: [ProductsServiceError.offline, .unavailable])
    func showsErrors(error: ProductsServiceError) async {
        let viewModel = ProductsViewModel(service: MockProductsService(result: .failure(error)))
        
        await viewModel.loadIfNeeded()
        
        #expect(viewModel.state == .failed(error))
        #expect(viewModel.visibleProducts.isEmpty)
    }
    
    @Test func retriesAfterAFailure() async {
        let attempts = Mutex(0)
        let service = MockProductsService { () throws(ProductsServiceError) in
            let attempt = attempts.withLock { $0 += 1; return $0 }
            guard attempt > 1 else { throw .offline }
            return TestProducts.all
        }
        let viewModel = ProductsViewModel(service: service)
        await viewModel.loadIfNeeded()
        
        await viewModel.retry()
        
        #expect(viewModel.state == .loaded(TestProducts.all))
    }
    
    @Test func keepsProductsWhenARefreshFails() async {
        let attempts = Mutex(0)
        let service = MockProductsService { () throws(ProductsServiceError) in
            let attempt = attempts.withLock { $0 += 1; return $0 }
            guard attempt == 1 else { throw .offline }
            return TestProducts.all
        }
        let viewModel = ProductsViewModel(service: service)
        await viewModel.loadIfNeeded()
        
        await viewModel.refresh()
        
        #expect(viewModel.state == .loaded(TestProducts.all))
    }
    
    @Test func refreshReplacesProductsAndFilterOptions() async {
        let refreshed = [TestProducts.crewSocks]
        let attempts = Mutex(0)
        let service = MockProductsService { () throws(ProductsServiceError) in
            let attempt = attempts.withLock { $0 += 1; return $0 }
            return attempt == 1 ? TestProducts.all : refreshed
        }
        let viewModel = ProductsViewModel(service: service)
        await viewModel.loadIfNeeded()
        
        await viewModel.refresh()
        
        #expect(viewModel.state == .loaded(refreshed))
        #expect(viewModel.filterOptions.types == ["Socks"])
    }
    
    @Test func refreshWithoutProductsReportsTheError() async {
        let viewModel = ProductsViewModel(service: MockProductsService(result: .failure(.offline)))
        
        await viewModel.refresh()
        
        #expect(viewModel.state == .failed(.offline))
    }
    
    @Test func doesNotFetchAgainAfterAFailureOnLoadIfNeeded() async {
        let fetchCount = Mutex(0)
        let service = MockProductsService { () throws(ProductsServiceError) in
            fetchCount.withLock { $0 += 1 }
            throw .offline
        }
        let viewModel = ProductsViewModel(service: service)
        
        await viewModel.loadIfNeeded()
        await viewModel.loadIfNeeded()
        
        #expect(fetchCount.withLock(\.self) == 1)
        #expect(viewModel.state == .failed(.offline))
    }
    
    @Test(arguments: [ProductsServiceError.offline, .unavailable])
    func returnsToIdleWhenCancelledDuringLoad(error: ProductsServiceError) async {
        let service = MockProductsService { () throws(ProductsServiceError) in
            try? await Task.sleep(for: .seconds(60))
            throw error
        }
        let viewModel = ProductsViewModel(service: service)
        let task = Task { await viewModel.loadIfNeeded() }
        
        task.cancel()
        await task.value
        
        #expect(viewModel.state == .idle)
    }
    
    @Test(arguments: [
        ("", [1, 2, 3]),
        ("speed", [1]),
        ("SHORTS", [2]),
        ("socks", [3]),
        ("court blue", [2]),
        ("navy leggings", [1]),
        ("navy socks", []),
        ("  ", [1, 2, 3]),
    ])
    func searchesTitleTypeAndColour(query: String, expectedIDs: [Int]) async {
        let viewModel = await Self.loadedViewModel()
        
        viewModel.searchText = query
        
        #expect(viewModel.visibleProducts.map(\.id) == expectedIDs)
    }
    
    @Test(arguments: [
        (ProductFilter(colours: ["navy"]), [1]),
        (ProductFilter(colours: ["navy", "black"]), [1, 3]),
        (ProductFilter(colours: ["white"]), [2]),
        (ProductFilter(types: ["Socks"]), [3]),
        (ProductFilter(labels: ["new"]), [2]),
        (ProductFilter(labels: ["new", "going-fast"]), [1, 2]),
        (ProductFilter(inStockOnly: true), [1, 3]),
        (ProductFilter(colours: ["blue"], inStockOnly: true), []),
        (ProductFilter(colours: ["navy", "blue"], types: ["Womens Shorts"]), [2]),
    ])
    func filtersProducts(filter: ProductFilter, expectedIDs: [Int]) async {
        let viewModel = await Self.loadedViewModel()
        
        viewModel.filter = filter
        
        #expect(viewModel.visibleProducts.map(\.id) == expectedIDs)
    }
    
    @Test func combinesSearchAndFilters() async {
        let viewModel = await Self.loadedViewModel()
        
        viewModel.searchText = "s"
        viewModel.filter = ProductFilter(inStockOnly: true)
        
        #expect(viewModel.visibleProducts.map(\.id) == [1, 3])
    }
    
    @Test func offersSortedFilterOptionsFromTheProducts() async {
        let viewModel = await Self.loadedViewModel()
        
        #expect(viewModel.filterOptions.colours == ["black", "blue", "navy", "white"])
        #expect(viewModel.filterOptions.types == ["Socks", "Womens Leggings", "Womens Shorts"])
        #expect(viewModel.filterOptions.labels == ["going-fast", "limited-edition", "new"])
    }
    
    @Test func reportsNoEmptyStateWithResults() async {
        let viewModel = await Self.loadedViewModel()
        
        #expect(viewModel.emptyState == nil)
    }
    
    @Test func reportsAnEmptyCatalogue() async {
        let viewModel = await Self.loadedViewModel([])
        
        #expect(viewModel.emptyState == .noProducts)
    }
    
    @Test func reportsNoSearchResults() async {
        let viewModel = await Self.loadedViewModel()
        
        viewModel.searchText = "hoodie"
        viewModel.filter = ProductFilter(inStockOnly: true)
        
        #expect(viewModel.emptyState == .noSearchResults("hoodie"))
    }
    
    @Test(arguments: ["hoodie", "  hoodie  "])
    func reportsNoSearchResultsWithTheTrimmedQuery(query: String) async {
        let viewModel = await Self.loadedViewModel()
        
        viewModel.searchText = query
        
        #expect(viewModel.emptyState == .noSearchResults("hoodie"))
    }
    
    @Test func reportsAnEmptyCatalogueEvenWhileSearching() async {
        let viewModel = await Self.loadedViewModel([])
        
        viewModel.searchText = "socks"
        
        #expect(viewModel.emptyState == .noProducts)
    }
    
    @Test func reportsNoEmptyStateBeforeLoadingOrOnFailure() async {
        let idle = ProductsViewModel(service: MockProductsService(result: .success([])))
        let failed = ProductsViewModel(service: MockProductsService(result: .failure(.unavailable)))
        await failed.loadIfNeeded()
        
        #expect(idle.emptyState == nil)
        #expect(failed.emptyState == nil)
    }
    
    @Test func reportsNoFilterResultsWhenSearchAloneWouldMatch() async {
        let viewModel = await Self.loadedViewModel()
        
        viewModel.searchText = "shorts"
        viewModel.filter = ProductFilter(inStockOnly: true)
        
        #expect(viewModel.emptyState == .noFilterResults)
    }
    
    @Test func clearsFilters() async {
        let viewModel = await Self.loadedViewModel()
        viewModel.filter = ProductFilter(colours: ["navy"], inStockOnly: true)
        
        viewModel.clearFilters()
        
        #expect(viewModel.filter == ProductFilter())
        #expect(!viewModel.filter.isActive)
    }
    
    @Test(arguments: [
        (ProductFilter(), 0),
        (ProductFilter(colours: ["navy", "black"]), 2),
        (ProductFilter(types: ["Socks"], labels: ["new"], inStockOnly: true), 3),
    ])
    func countsActiveFilters(filter: ProductFilter, expected: Int) {
        #expect(filter.activeCount == expected)
        #expect(filter.isActive == (expected > 0))
    }
    
    @Test func restoresAPersistedFilter() {
        let filter = ProductFilter(colours: ["navy"], types: ["Socks"], labels: ["new"], inStockOnly: true)
        let viewModel = ProductsViewModel(service: MockProductsService(result: .success([])))
        
        viewModel.restoreFilter(from: ProductFilter.encoded(filter))
        
        #expect(viewModel.filter == filter)
    }
    
    @Test(arguments: [Data(), Data("not json".utf8)])
    func ignoresUnreadablePersistedFilters(data: Data) {
        let viewModel = ProductsViewModel(service: MockProductsService(result: .success([])))
        viewModel.filter = ProductFilter(inStockOnly: true)
        
        viewModel.restoreFilter(from: data)
        
        #expect(viewModel.filter == ProductFilter(inStockOnly: true))
    }
    
    @Test func summarisesVisibleResults() async {
        let viewModel = await Self.loadedViewModel()
        
        viewModel.filter = ProductFilter(inStockOnly: true)
        
        #expect(viewModel.resultsSummary == "2 products")
    }
}
