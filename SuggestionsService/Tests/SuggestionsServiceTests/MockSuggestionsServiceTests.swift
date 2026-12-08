import ProductsServiceInterface
import SuggestionsServiceMocks
import Testing

struct MockSuggestionsServiceTests {
    @Test func returnsGivenProducts() async throws {
        let product = Product(id: 1, title: "Socks", isInStock: true)

        let suggestions = try await MockSuggestionsService(result: .success([product])).fetchSuggestions(basedOn: [])

        #expect(suggestions == [product])
    }

    @Test func throwsGivenError() async {
        await #expect(throws: ProductsServiceError.unavailable) {
            try await MockSuggestionsService(result: .failure(.unavailable)).fetchSuggestions(basedOn: [])
        }
    }
}
