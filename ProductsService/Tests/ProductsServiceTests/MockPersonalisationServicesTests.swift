import ProductsServiceInterface
import ProductsServiceMocks
import Testing

struct MockPersonalisationServicesTests {
    @Test func recentPurchasesReturnsGivenProducts() async throws {
        let product = Product(id: 1, title: "Socks", isInStock: true)

        let purchases = try await MockRecentPurchasesService(result: .success([product])).fetchRecentPurchases()

        #expect(purchases == [product])
    }

    @Test func recentPurchasesThrowsGivenError() async {
        await #expect(throws: ProductsServiceError.offline) {
            try await MockRecentPurchasesService(result: .failure(.offline)).fetchRecentPurchases()
        }
    }

    @Test func suggestionsReturnGivenProducts() async throws {
        let product = Product(id: 1, title: "Socks", isInStock: true)

        let suggestions = try await MockSuggestionsService(result: .success([product])).fetchSuggestions(basedOn: [])

        #expect(suggestions == [product])
    }

    @Test func suggestionsThrowGivenError() async {
        await #expect(throws: ProductsServiceError.unavailable) {
            try await MockSuggestionsService(result: .failure(.unavailable)).fetchSuggestions(basedOn: [])
        }
    }

    @Test func fixturesServeFivePurchasesAndFiveSuggestions() async throws {
        let purchases = try await MockRecentPurchasesService.fixture.fetchRecentPurchases()
        let suggestions = try await MockSuggestionsService.fixture.fetchSuggestions(basedOn: purchases)

        #expect(purchases.count == 5)
        #expect(suggestions.count == 5)
    }
}
