import Foundation

public struct ProductsSnapshot: Hashable, Sendable {
    public var products: [ProductResponse]
    public var fetchedAt: Date
    public var isStale: Bool
    
    public init(products: [ProductResponse], fetchedAt: Date, isStale: Bool = false) {
        self.products = products
        self.fetchedAt = fetchedAt
        self.isStale = isStale
    }
}
