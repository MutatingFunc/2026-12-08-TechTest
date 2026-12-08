import Foundation
import ProductsServiceFixtures
import ProductsServiceInterface
import ProductsServiceMocks
import SuggestionsService
import Testing

struct SuggestionsServiceImplementationTests {
    private static func suggestions(from products: [Product], basedOn purchases: [Product]) async throws -> [Product] {
        let service = SuggestionsServiceImplementation(productsService: MockProductsService(result: .success(products)))
        return try await service.fetchSuggestions(basedOn: purchases)
    }

    @Test func excludesPurchasesAndOutOfStockProducts() async throws {
        let purchase = Product(id: 1, title: "Speed Leggings", isInStock: true)
        let inStock = Product(id: 2, title: "Speed Shorts", isInStock: true)
        let outOfStock = Product(id: 3, title: "Speed Tights", isInStock: false)

        let suggestions = try await Self.suggestions(from: [purchase, inStock, outOfStock], basedOn: [purchase])

        #expect(suggestions.map(\.id) == [2])
    }

    @Test func returnsAtMostFive() async throws {
        let products = (1...8).map { Product(id: $0, title: "Product \($0)", isInStock: true) }

        let suggestions = try await Self.suggestions(from: products, basedOn: [products[0]])

        #expect(suggestions.count == 5)
    }

    @Test func ranksTheMostSimilarProductFirst() async throws {
        let purchase = Product(id: 1, title: "Speed Leggings", baseColourNames: ["blue"], isInStock: true)
        let dissimilar = Product(id: 2, title: "Studio Hoodie", baseColourNames: ["red"], isInStock: true)
        let similar = Product(id: 3, title: "Speed Shorts", baseColourNames: ["blue"], isInStock: true)

        let suggestions = try await Self.suggestions(from: [purchase, dissimilar, similar], basedOn: [purchase])

        #expect(suggestions.map(\.id) == [3, 2])
    }

    @Test(arguments: [ProductsServiceError.offline, .unavailable])
    func propagatesErrors(error: ProductsServiceError) async {
        let service = SuggestionsServiceImplementation(productsService: MockProductsService(result: .failure(error)))

        await #expect(throws: error) {
            try await service.fetchSuggestions(basedOn: [])
        }
    }

    @Test func suggestsFiveInStockFixtureProductsDeterministically() async throws {
        let purchases = Array(try await MockProductsService.fixture.fetchProducts().filter { $0.baseColourNames.contains("blue") }.prefix(5))
        let service = SuggestionsServiceImplementation(productsService: MockProductsService.fixture)

        let first = try await service.fetchSuggestions(basedOn: purchases)
        let second = try await service.fetchSuggestions(basedOn: purchases)

        #expect(first.count == 5)
        #expect(first.allSatisfy { $0.isInStock })
        #expect(Set(first.map(\.id)).isDisjoint(with: purchases.map(\.id)))
        #expect(first.map(\.id) == second.map(\.id))
    }
}
