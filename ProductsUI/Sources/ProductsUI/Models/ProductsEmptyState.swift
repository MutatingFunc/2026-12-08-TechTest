enum ProductsEmptyState: Equatable, Sendable {
    case noProducts
    case noSearchResults(String)
    case noFilterResults
}
