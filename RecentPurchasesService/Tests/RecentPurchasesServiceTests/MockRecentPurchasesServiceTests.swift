import ProductsServiceInterface
import RecentPurchasesServiceMocks
import Testing

struct MockRecentPurchasesServiceTests {
    @Test func returnsGivenProducts() async throws {
        let product = Product(id: 1, title: "Socks", isInStock: true)

        let purchases = try await MockRecentPurchasesService(result: .success([product])).fetchRecentPurchases()

        #expect(purchases == [product])
    }

    @Test func throwsGivenError() async {
        await #expect(throws: ProductsServiceError.offline) {
            try await MockRecentPurchasesService(result: .failure(.offline)).fetchRecentPurchases()
        }
    }
}
