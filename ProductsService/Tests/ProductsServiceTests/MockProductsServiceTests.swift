import ProductsServiceInterface
import ProductsServiceFixtures
import ProductsServiceMocks
import Testing

struct MockProductsServiceTests {
    @Test func returnsGivenProducts() async throws {
        let product = Product(id: 1, title: "Socks", isInStock: true)
        
        let products = try await MockProductsService(result: .success([product])).fetchProducts()
        
        #expect(products == [product])
    }
    
    @Test func throwsGivenError() async {
        await #expect(throws: ProductsServiceError.offline) {
            try await MockProductsService(result: .failure(.offline)).fetchProducts()
        }
    }
    
    @Test func fixtureServesExamplePayload() async throws {
        let products = try await MockProductsService.fixture.fetchProducts()
        
        #expect(products.count == 60)
        #expect(products.first?.title == "Speed Leggings")
    }
}
