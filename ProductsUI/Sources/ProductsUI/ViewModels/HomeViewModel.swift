import Foundation
import Observation
import ProductsServiceInterface

@MainActor
@Observable
final class HomeViewModel {
    private(set) var state: LoadState<HomeContent> = .idle
    let profile: UserProfile
    
    @ObservationIgnored private let recentPurchasesService: any RecentPurchasesService
    @ObservationIgnored private let suggestionsService: any SuggestionsService
    
    init(
        recentPurchasesService: any RecentPurchasesService,
        suggestionsService: any SuggestionsService,
        profile: UserProfile
    ) {
        self.recentPurchasesService = recentPurchasesService
        self.suggestionsService = suggestionsService
        self.profile = profile
    }
    
    var greeting: String {
        let name = profile.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? "Welcome" : "Welcome, \(name)"
    }
    
    func loadIfNeeded() async {
        guard state == .idle else { return }
        await load()
    }
    
    func retry() async {
        await load()
    }
    
    private func load() async {
        state = .loading
        do {
            let purchases = try await recentPurchasesService.fetchRecentPurchases()
            let suggestions = try await suggestionsService.fetchSuggestions(basedOn: purchases)
            state = .loaded(HomeContent(purchases: purchases, suggestions: suggestions))
        } catch {
            state = Task.isCancelled ? .idle : .failed(error)
        }
    }
}
