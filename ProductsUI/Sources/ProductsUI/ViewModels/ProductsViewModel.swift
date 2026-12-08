import Foundation
import Observation
import ProductsServiceInterface
import ProductsUIComponents

@MainActor
@Observable
public final class ProductsViewModel {
    private(set) var state: LoadState<[Product]> = .idle
    private(set) var filterOptions = ProductFilterOptions()
    private(set) var staleFetchedAt: Date?
    var searchText = ""
    var filter = ProductFilter()
    public var isSearchPresented = false
    
    @ObservationIgnored private let service: any ProductsService
    
    public init(service: any ProductsService) {
        self.service = service
    }
    
    var visibleProducts: [Product] {
        products.filter { matchesSearch($0) && filter.matches($0) }
    }
    
    var emptyState: ProductsEmptyState? {
        guard let products = state.value, visibleProducts.isEmpty else { return nil }
        if products.isEmpty {
            return .noProducts
        }
        if !searchTerms.isEmpty, !products.contains(where: matchesSearch) {
            return .noSearchResults(searchText.trimmingCharacters(in: .whitespaces))
        }
        return .noFilterResults
    }
    
    var resultsSummary: String {
        let count = visibleProducts.count
        return "\(count) \(count == 1 ? "product" : "products")"
    }
    
    var isShowingStaleData: Bool {
        staleFetchedAt != nil
    }
    
    func loadIfNeeded() async {
        guard state == .idle else { return }
        await load()
    }
    
    func retry() async {
        await load(forceRefresh: true)
    }
    
    func retryStale() async {
        await refresh()
    }
    
    func refresh() async {
        do {
            apply(try await service.loadProducts(forceRefresh: true))
        } catch {
            guard state.value == nil, !Task.isCancelled else { return }
            state = .failed(error)
        }
    }
    
    func clearFilters() {
        filter = ProductFilter()
    }
    
    func restoreFilter(from data: Data) {
        guard let restored = ProductFilter.decoded(from: data) else { return }
        filter = restored
    }
    
    private var products: [Product] {
        state.value ?? []
    }
    
    private var searchTerms: [Substring] {
        searchText.split(whereSeparator: \.isWhitespace)
    }
    
    private func load(forceRefresh: Bool = false) async {
        state = .loading
        do {
            apply(try await service.loadProducts(forceRefresh: forceRefresh))
        } catch {
            state = Task.isCancelled ? .idle : .failed(error)
        }
    }
    
    private func apply(_ loaded: LoadedProducts) {
        state = .loaded(loaded.products)
        filterOptions = ProductFilterOptions(products: loaded.products)
        staleFetchedAt = loaded.isStale ? loaded.fetchedAt : nil
    }
    
    private func matchesSearch(_ product: Product) -> Bool {
        let fields = [product.title, product.type, product.colourName].compactMap(\.self)
        return searchTerms.allSatisfy { term in
            fields.contains { $0.localizedStandardContains(term) }
        }
    }
}
