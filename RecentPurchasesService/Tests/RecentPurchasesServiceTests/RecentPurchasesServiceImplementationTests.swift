import Foundation
import ProductsServiceFixtures
import ProductsServiceInterface
import ProductsServiceMocks
import RecentPurchasesService
import Testing

struct RecentPurchasesServiceImplementationTests {
    private static func product(_ id: Int, colours: [String] = ["blue"], day: Int?) -> Product {
        Product(
            id: id,
            title: "Product \(id)",
            baseColourNames: colours,
            isInStock: true,
            featuredImageCreatedAt: day.map { Date(timeIntervalSince1970: Double($0) * 86_400) }
        )
    }
    
    private static func purchases(from products: [Product]) async throws -> [Product] {
        let service = RecentPurchasesServiceImplementation(productsService: MockProductsService(result: .success(products)))
        return try await service.fetchRecentPurchases()
    }
    
    @Test func returnsTheFiveOldestBlueProductsNewestFirst() async throws {
        let products = [
            Self.product(1, day: 7),
            Self.product(2, colours: ["navy"], day: 1),
            Self.product(3, day: 3),
            Self.product(4, colours: ["black"], day: 2),
            Self.product(5, colours: ["blue", "white"], day: 5),
            Self.product(6, day: 4),
            Self.product(7, day: 6),
            Self.product(8, day: 8),
        ]
        
        let purchases = try await Self.purchases(from: products)
        
        #expect(purchases.map(\.id) == [1, 7, 5, 6, 3])
    }
    
    @Test func ordersUndatedProductsBeforeDatedOnesByDescendingID() async throws {
        let products = [Self.product(9, day: nil), Self.product(4, day: nil), Self.product(7, day: 30)]
        
        let purchases = try await Self.purchases(from: products)
        
        #expect(purchases.map(\.id) == [9, 4, 7])
    }
    
    @Test func breaksDateTiesByID() async throws {
        let products = [Self.product(2, day: 1), Self.product(1, day: 1)]
        
        let purchases = try await Self.purchases(from: products)
        
        #expect(purchases.map(\.id) == [2, 1])
    }
    
    @Test func returnsNothingWithoutBlueProducts() async throws {
        let purchases = try await Self.purchases(from: [Self.product(1, colours: ["red"], day: 1)])
        
        #expect(purchases.isEmpty)
    }
    
    @Test(arguments: [ProductsServiceError.offline, .unavailable])
    func propagatesErrors(error: ProductsServiceError) async {
        let service = RecentPurchasesServiceImplementation(productsService: MockProductsService(result: .failure(error)))
        
        await #expect(throws: error) {
            try await service.fetchRecentPurchases()
        }
    }
    
    @Test func selectsTheOldestBlueProductsInTheFixtureNewestFirst() async throws {
        let service = RecentPurchasesServiceImplementation(productsService: MockProductsService.fixture)
        
        let purchases = try await service.fetchRecentPurchases()
        
        #expect(purchases.map(\.id) == [6703192768611, 6653271638115, 6671300624483, 6693920505955, 6653271310435])
    }
}
