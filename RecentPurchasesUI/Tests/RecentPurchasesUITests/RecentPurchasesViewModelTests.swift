import ProductsServiceInterface
import ProductsUIComponents
@testable import RecentPurchasesUI
import RecentPurchasesServiceMocks
import Testing

@MainActor
struct RecentPurchasesViewModelTests {
    private static let socks = Product(id: 1, title: "Socks", isInStock: true)
    
    @Test func startsIdle() {
        let viewModel = RecentPurchasesViewModel(service: MockRecentPurchasesService(result: .success([])))
        
        #expect(viewModel.state == .idle)
    }
    
    @Test func loadsAndReturnsThePurchases() async {
        let viewModel = RecentPurchasesViewModel(service: MockRecentPurchasesService(result: .success([Self.socks])))
        
        let purchases = await viewModel.load()
        
        #expect(purchases == [Self.socks])
        #expect(viewModel.state == .loaded([Self.socks]))
    }
    
    @Test(arguments: [ProductsServiceError.offline, .unavailable])
    func showsErrorsAndReturnsNoPurchases(error: ProductsServiceError) async {
        let viewModel = RecentPurchasesViewModel(service: MockRecentPurchasesService(result: .failure(error)))
        
        let purchases = await viewModel.load()
        
        #expect(purchases.isEmpty)
        #expect(viewModel.state == .failed(error))
    }
    
    @Test func loadsAnEmptyHistory() async {
        let viewModel = RecentPurchasesViewModel(service: MockRecentPurchasesService(result: .success([])))
        
        let purchases = await viewModel.load()
        
        #expect(purchases.isEmpty)
        #expect(viewModel.state == .loaded([]))
    }
    
    @Test func returnsToIdleWhenCancelledDuringLoad() async {
        let viewModel = RecentPurchasesViewModel(service: MockRecentPurchasesService { () throws(ProductsServiceError) in
            try? await Task.sleep(for: .seconds(60))
            throw .offline
        })
        let task = Task { await viewModel.load() }
        
        task.cancel()
        let purchases = await task.value
        
        #expect(purchases.isEmpty)
        #expect(viewModel.state == .idle)
    }
}
