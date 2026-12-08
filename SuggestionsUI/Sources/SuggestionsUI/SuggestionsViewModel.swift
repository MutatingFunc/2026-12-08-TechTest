import Observation
import ProductsServiceInterface
import ProductsUIComponents
import SuggestionsServiceInterface

@MainActor
@Observable
public final class SuggestionsViewModel {
    public private(set) var state: LoadState<[Product]> = .idle
    
    @ObservationIgnored private let service: any SuggestionsService
    
    public init(service: any SuggestionsService) {
        self.service = service
    }
    
    public func load(basedOn purchases: [Product]) async {
        state = .loading
        do {
            state = .loaded(try await service.fetchSuggestions(basedOn: purchases))
        } catch {
            state = Task.isCancelled ? .idle : .failed(error)
        }
    }
    
    public func refresh(basedOn purchases: [Product]) async {
        do {
            state = .loaded(try await service.fetchSuggestions(basedOn: purchases))
        } catch {
            guard state.value == nil, !Task.isCancelled else { return }
            state = .failed(error)
        }
    }
}
