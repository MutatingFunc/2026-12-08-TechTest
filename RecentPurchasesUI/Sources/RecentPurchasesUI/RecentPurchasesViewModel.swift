import Observation
import ProductsServiceInterface
import ProductsUIComponents
import RecentPurchasesServiceInterface

@MainActor
@Observable
public final class RecentPurchasesViewModel {
    public private(set) var state: LoadState<[Product]> = .idle
    
    @ObservationIgnored private let service: any RecentPurchasesService
    
    public init(service: any RecentPurchasesService) {
        self.service = service
    }
    
    @discardableResult
    public func load() async -> [Product] {
        state = .loading
        do {
            let purchases = try await service.fetchRecentPurchases()
            state = .loaded(purchases)
            return purchases
        } catch {
            state = Task.isCancelled ? .idle : .failed(error)
            return []
        }
    }
}
