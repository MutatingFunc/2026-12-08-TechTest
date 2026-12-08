import Foundation
import Observation
import ProductsServiceInterface
import RecentPurchasesServiceInterface
import RecentPurchasesUI
import SharedUI
import SuggestionsServiceInterface
import SuggestionsUI

@MainActor
@Observable
public final class HomeViewModel {
    public let profile: UserProfile
    public let recentPurchases: RecentPurchasesViewModel
    public let suggestions: SuggestionsViewModel
    
    public init(
        recentPurchasesService: any RecentPurchasesService,
        suggestionsService: any SuggestionsService,
        profile: UserProfile
    ) {
        recentPurchases = RecentPurchasesViewModel(service: recentPurchasesService)
        suggestions = SuggestionsViewModel(service: suggestionsService)
        self.profile = profile
    }
    
    public var greeting: String {
        let name = profile.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? "Welcome" : "Welcome, \(name)"
    }
    
    public func loadIfNeeded() async {
        guard recentPurchases.state == .idle else { return }
        await load()
    }
    
    public func retry() async {
        await load()
    }
    
    private func load() async {
        let purchases = await recentPurchases.load()
        guard !Task.isCancelled else { return }
        await suggestions.load(basedOn: purchases)
    }
}
