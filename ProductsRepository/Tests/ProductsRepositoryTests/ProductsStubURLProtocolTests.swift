import Foundation
import ProductsRepository
import ProductsRepositoryMocks
import SharedMocks
import Testing

struct ProductsStubURLProtocolTests {
    @Test func servesExamplePayloadForProductsEndpoint() async throws {
        let session = URLSession.mock(stubbing: [ProductsStubURLProtocol.self])
        let repository = ProductsRepositoryImplementation(session: session, store: .inMemory())
        
        let products = try await repository.fetchProducts().products
        
        #expect(products.count == 60)
        #expect(products.first?.title == "Speed Leggings")
    }
    
    @Test func doesNotClaimOtherURLs() throws {
        let otherURL = try #require(URL(string: "https://cdn.develop.gymshark.com/training/other.json"))
        
        #expect(ProductsStubURLProtocol.canInit(with: URLRequest(url: otherURL)) == false)
    }
}
