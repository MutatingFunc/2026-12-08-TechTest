import Foundation
import ProductsRepository
import ProductsRepositoryInterface
import Shared
import SharedMocks
import Testing

struct ProductsRepositoryCachingTests {
    private let endpoint = CacheTestEndpoint()
    private let clock = TestClock()
    private let session = URLSession.mock(stubbing: [CacheTestStub.self])
    
    private func makeRepository(store: ProductsStore = .inMemory()) -> ProductsRepositoryImplementation {
        ProductsRepositoryImplementation(
            session: session,
            url: endpoint.url,
            store: store,
            now: { [clock] in clock.now }
        )
    }
    
    @Test func firstFetchAfterLaunchHitsTheAPI() async throws {
        let snapshot = try await makeRepository().fetchProducts()
        
        #expect(endpoint.requestCount == 1)
        #expect(snapshot.products.map(\.id) == [1])
        #expect(snapshot.fetchedAt == clock.now)
        #expect(snapshot.isStale == false)
    }
    
    @Test func firstFetchAfterLaunchIgnoresAFreshCacheFromAnEarlierLaunch() async throws {
        let store = ProductsStore.inMemory()
        _ = try await makeRepository(store: store).fetchProducts()
        clock.advance(by: 10)
        
        let relaunched = makeRepository(store: store)
        let snapshot = try await relaunched.fetchProducts()
        
        #expect(endpoint.requestCount == 2)
        #expect(snapshot.fetchedAt == clock.now)
    }
    
    @Test func servesCacheWhileUnderFiveMinutesOld() async throws {
        let repository = makeRepository()
        let first = try await repository.fetchProducts()
        clock.advance(by: 299)
        
        let second = try await repository.fetchProducts()
        
        #expect(endpoint.requestCount == 1)
        #expect(second.products == first.products)
        #expect(second.fetchedAt == first.fetchedAt)
        #expect(second.isStale == false)
    }
    
    @Test func refetchesOnceCacheIsFiveMinutesOld() async throws {
        let repository = makeRepository()
        _ = try await repository.fetchProducts()
        clock.advance(by: 300)
        endpoint.setPayload(#"{"hits": [{"id": 2, "title": "Crew Socks", "inStock": true}]}"#)
        
        let snapshot = try await repository.fetchProducts()
        
        #expect(endpoint.requestCount == 2)
        #expect(snapshot.products.map(\.id) == [2])
        #expect(snapshot.fetchedAt == clock.now)
    }
    
    @Test func forcedRefreshBypassesAFreshCache() async throws {
        let repository = makeRepository()
        _ = try await repository.fetchProducts()
        clock.advance(by: 1)
        
        let snapshot = try await repository.fetchProducts(forceRefresh: true)
        
        #expect(endpoint.requestCount == 2)
        #expect(snapshot.fetchedAt == clock.now)
        #expect(snapshot.isStale == false)
    }
    
    @Test func servesStaleCacheWhenRefetchFails() async throws {
        let repository = makeRepository()
        let first = try await repository.fetchProducts()
        clock.advance(by: 301)
        endpoint.setOffline(true)
        
        let snapshot = try await repository.fetchProducts()
        
        #expect(snapshot.products == first.products)
        #expect(snapshot.fetchedAt == first.fetchedAt)
        #expect(snapshot.isStale)
    }
    
    @Test func servesStaleCacheWhenForcedRefreshFails() async throws {
        let repository = makeRepository()
        _ = try await repository.fetchProducts()
        endpoint.setOffline(true)
        
        let snapshot = try await repository.fetchProducts(forceRefresh: true)
        
        #expect(snapshot.isStale)
    }
    
    @Test func servesStaleCacheFromEarlierLaunchWhenFirstFetchFails() async throws {
        let store = ProductsStore.inMemory()
        let original = try await makeRepository(store: store).fetchProducts()
        endpoint.setOffline(true)
        
        let snapshot = try await makeRepository(store: store).fetchProducts()
        
        #expect(snapshot.products == original.products)
        #expect(snapshot.isStale)
    }
    
    @Test func retriesTheAPIAfterAFailedFirstFetchEvenIfCacheIsFresh() async throws {
        let store = ProductsStore.inMemory()
        _ = try await makeRepository(store: store).fetchProducts()
        let relaunched = makeRepository(store: store)
        endpoint.setOffline(true)
        _ = try await relaunched.fetchProducts()
        endpoint.setOffline(false)
        
        let snapshot = try await relaunched.fetchProducts()
        
        #expect(endpoint.requestCount == 3)
        #expect(snapshot.isStale == false)
    }
    
    @Test func throwsWhenFetchFailsWithoutACache() async {
        endpoint.setOffline(true)
        
        let error = await #expect(throws: ProductsRepositoryError.self) {
            try await makeRepository().fetchProducts()
        }
        
        guard case .transport(let urlError) = error else {
            Issue.record("Expected a transport error, got \(String(describing: error))")
            return
        }
        #expect(urlError.code == .notConnectedToInternet)
    }
    
    @Test func doesNotCacheAFailedFetch() async {
        let store = ProductsStore.inMemory()
        endpoint.setPayload("not json")
        _ = try? await makeRepository(store: store).fetchProducts()
        endpoint.setPayload(#"{"hits": []}"#)
        endpoint.setOffline(true)
        
        await #expect(throws: ProductsRepositoryError.self) {
            try await makeRepository(store: store).fetchProducts()
        }
    }
    
    @Test func roundTripsEveryProductFieldThroughTheStore() async throws {
        let featured = ImageReference(url: try #require(URL(string: "https://cdn.test/featured.jpg")), altText: "Model")
        let product = ProductResponse(
            id: 9,
            title: "Speed Leggings",
            descriptionHTML: "<p>Run</p>",
            type: "Leggings",
            colour: "Navy",
            fit: "Slim",
            price: Price(amount: Decimal(string: "49.99")!, currencyCode: "GBP"),
            isInStock: false,
            labels: [.goingFast, ProductLabel(rawValue: "other")],
            gender: ["f"],
            featuredImage: featured,
            featuredImageCreatedAt: Date(timeIntervalSince1970: 1_649_254_794),
            images: [featured, ImageReference(url: try #require(URL(string: "https://cdn.test/back.jpg")))],
            sizes: [ProductSize(name: "xs", isInStock: true), ProductSize(name: "s", isInStock: false)]
        )
        let store = ProductsStore.inMemory()
        let repository = makeRepository(store: store)
        endpoint.setPayload(#"""
            {"hits": [{
                "id": 9, "title": "Speed Leggings", "description": "<p>Run</p>", "type": "Leggings",
                "colour": "Navy", "fit": "Slim", "price": 49.99, "inStock": false,
                "labels": ["going-fast", "other"], "gender": ["f"],
                "featuredMedia": {"src": "https://cdn.test/featured.jpg", "created_at": "2022-04-06T15:19:54+01:00", "alt": "Model"},
                "media": [{"src": "https://cdn.test/featured.jpg", "alt": "Model"}, {"src": "https://cdn.test/back.jpg"}],
                "availableSizes": [{"size": "xs", "inStock": true}, {"size": "s", "inStock": false}]
            }]}
            """#)
        _ = try await repository.fetchProducts()
        endpoint.setOffline(true)
        
        let cached = try await makeRepository(store: store).fetchProducts()
        
        #expect(cached.products == [product])
    }
    
    @Test func preservesAPIOrdering() async throws {
        endpoint.setPayload(#"{"hits": [{"id": 3, "title": "C", "inStock": true}, {"id": 1, "title": "A", "inStock": true}, {"id": 2, "title": "B", "inStock": true}]}"#)
        let store = ProductsStore.inMemory()
        _ = try await makeRepository(store: store).fetchProducts()
        endpoint.setOffline(true)
        
        let cached = try await makeRepository(store: store).fetchProducts()
        
        #expect(cached.products.map(\.id) == [3, 1, 2])
    }
}
