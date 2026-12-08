import Foundation

public struct LoadedProducts: Hashable, Sendable {
    public var products: [Product]
    public var fetchedAt: Date
    public var isStale: Bool
    
    public init(products: [Product], fetchedAt: Date, isStale: Bool = false) {
        self.products = products
        self.fetchedAt = fetchedAt
        self.isStale = isStale
    }
}
