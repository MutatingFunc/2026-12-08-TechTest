import ProductsServiceInterface
import ProductsUIComponents
@testable import SuggestionsUI
import SuggestionsServiceMocks
import Synchronization
import Testing

@MainActor
struct SuggestionsViewModelTests {
    private static let leggings = Product(id: 1, title: "Leggings", isInStock: true)
    private static let socks = Product(id: 2, title: "Socks", isInStock: true)
    
    @Test func startsIdle() {
        let viewModel = SuggestionsViewModel(service: MockSuggestionsService(result: .success([])))
        
        #expect(viewModel.state == .idle)
    }
    
    @Test func loadsSuggestions() async {
        let viewModel = SuggestionsViewModel(service: MockSuggestionsService(result: .success([Self.socks])))
        
        await viewModel.load(basedOn: [Self.leggings])
        
        #expect(viewModel.state == .loaded([Self.socks]))
    }
    
    @Test func basesSuggestionsOnTheGivenPurchases() async {
        let received = Mutex<[Product]>([])
        let viewModel = SuggestionsViewModel(service: MockSuggestionsService { purchases throws(ProductsServiceError) in
            received.withLock { $0 = purchases }
            return []
        })
        
        await viewModel.load(basedOn: [Self.leggings])
        
        #expect(received.withLock(\.self) == [Self.leggings])
    }
    
    @Test(arguments: [ProductsServiceError.offline, .unavailable])
    func showsErrors(error: ProductsServiceError) async {
        let viewModel = SuggestionsViewModel(service: MockSuggestionsService(result: .failure(error)))
        
        await viewModel.load(basedOn: [])
        
        #expect(viewModel.state == .failed(error))
    }
}
