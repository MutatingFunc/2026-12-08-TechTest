import ProductsServiceInterface

struct HomeContent: Equatable, Sendable {
    var purchases: [Product]
    var suggestions: [Product]
}
