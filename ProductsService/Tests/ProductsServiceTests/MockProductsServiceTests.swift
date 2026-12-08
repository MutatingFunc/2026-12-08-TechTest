import Foundation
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
    
    @Test func fetchProductsReturnsFreshProducts() async throws {
        let loaded = try await MockProductsService(result: .success([])).loadProducts(forceRefresh: false)
        
        #expect(loaded.isStale == false)
    }
    
    @Test func returnsGivenLoadedProductsIncludingStaleFlag() async throws {
        let loaded = LoadedProducts(products: [], fetchedAt: Date(timeIntervalSince1970: 5), isStale: true)
        
        let result = try await MockProductsService(loaded: loaded).loadProducts(forceRefresh: true)
        
        #expect(result == loaded)
    }
    
    @Test func passesForceRefreshToLoadClosure() async throws {
        let service = MockProductsService { forceRefresh throws(ProductsServiceError) in
            LoadedProducts(products: [], fetchedAt: .distantPast, isStale: forceRefresh)
        }
        
        #expect(try await service.loadProducts(forceRefresh: true).isStale)
        #expect(try await service.loadProducts(forceRefresh: false).isStale == false)
    }
    
    @Test func fixtureServesExamplePayload() async throws {
        let products = try await MockProductsService.fixture.fetchProducts()
        
        #expect(products.count == 60)
        #expect(products.first?.title == "Speed Leggings")
    }
}
