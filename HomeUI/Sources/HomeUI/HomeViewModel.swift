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
    private(set) var staleFetchedAt: Date?
    
    @ObservationIgnored private let productsService: (any ProductsService)?
    
    public init(
        recentPurchasesService: any RecentPurchasesService,
        suggestionsService: any SuggestionsService,
        profile: UserProfile,
        productsService: (any ProductsService)? = nil
    ) {
        self.productsService = productsService
        recentPurchases = RecentPurchasesViewModel(service: recentPurchasesService)
        suggestions = SuggestionsViewModel(service: suggestionsService)
        self.profile = profile
    }
    
    public var greeting: String {
        let name = profile.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? "Welcome" : "Welcome, \(name)"
    }
    
    var isShowingStaleData: Bool {
        staleFetchedAt != nil
    }
    
    public func loadIfNeeded() async {
        guard recentPurchases.state == .idle else { return }
        await load()
    }
    
    public func retry() async {
        await load(forceRefresh: true)
    }
    
    public func refresh() async {
        await updateStaleness(forceRefresh: true)
        guard !Task.isCancelled else { return }
        let purchases = await recentPurchases.refresh()
        guard !Task.isCancelled else { return }
        await suggestions.refresh(basedOn: purchases)
    }
    
    private func updateStaleness(forceRefresh: Bool) async {
        guard let productsService else { return }
        let loaded = try? await productsService.loadProducts(forceRefresh: forceRefresh)
        guard !Task.isCancelled else { return }
        staleFetchedAt = loaded.flatMap { $0.isStale ? $0.fetchedAt : nil }
    }
    
    private func load(forceRefresh: Bool = false) async {
        await updateStaleness(forceRefresh: forceRefresh)
        guard !Task.isCancelled else { return }
        let purchases = await recentPurchases.load()
        guard !Task.isCancelled else { return }
        await suggestions.load(basedOn: purchases)
    }
}
