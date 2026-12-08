import Foundation
import ProductsServiceInterface
import RecentPurchasesServiceInterface

public struct RecentPurchasesServiceImplementation: RecentPurchasesService {
    static let purchasedBaseColour = "blue"
    static let purchaseCount = 5
    
    private let productsService: any ProductsService
    
    public init(productsService: any ProductsService) {
        self.productsService = productsService
    }
    
    public func fetchRecentPurchases() async throws(ProductsServiceError) -> [Product] {
        let purchases = try await productsService.fetchProducts()
            .filter { $0.baseColourNames.contains(Self.purchasedBaseColour) }
            .sorted { Self.isOlder($1, than: $0) }
            .prefix(Self.purchaseCount)
        return Array(purchases)
    }
    
    private static func isOlder(_ lhs: Product, than rhs: Product) -> Bool {
        switch (lhs.featuredImageCreatedAt, rhs.featuredImageCreatedAt) {
        case let (lhsDate?, rhsDate?) where lhsDate != rhsDate:
            lhsDate < rhsDate
        case (.some, .none):
            true
        case (.none, .some):
            false
        case _:
            lhs.id < rhs.id
        }
    }
}
