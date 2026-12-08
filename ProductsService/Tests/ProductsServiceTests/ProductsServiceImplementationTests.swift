import Foundation
import ProductsRepositoryInterface
@testable import ProductsService
import ProductsServiceInterface
import Shared
import SwiftUI
import Synchronization
import Testing

private struct StubProductsRepository: ProductsRepository {
    var result: Result<ProductsSnapshot, ProductsRepositoryError>
    var onFetch: @Sendable (Bool) -> () = { _ in }
    
    func fetchProducts(forceRefresh: Bool) async throws(ProductsRepositoryError) -> ProductsSnapshot {
        onFetch(forceRefresh)
        return try result.get()
    }
    
    init(result: Result<ProductsSnapshot, ProductsRepositoryError>, onFetch: @escaping @Sendable (Bool) -> () = { _ in }) {
        self.result = result
        self.onFetch = onFetch
    }
    
    init(products: [ProductResponse]) {
        self.init(result: .success(ProductsSnapshot(products: products, fetchedAt: .distantPast)))
    }
}

struct ProductsServiceImplementationTests {
    @Test func mapsRepositoryResponsesToProducts() async throws {
        let featuredImage = ImageReference(url: try #require(URL(string: "https://cdn.test/featured.jpg")), altText: "Model running")
        let response = ProductResponse(
            id: 1,
            title: "Speed Leggings",
            descriptionHTML: "<p><strong>RUN</strong></p>",
            type: "Womens Leggings",
            colour: "Black/Grey",
            fit: "Slim",
            price: Price(amount: 50, currencyCode: "GBP"),
            isInStock: true,
            labels: [.goingFast],
            gender: ["f"],
            featuredImage: featuredImage,
            featuredImageCreatedAt: Date(timeIntervalSince1970: 1_649_254_794),
            images: [featuredImage, ImageReference(url: try #require(URL(string: "https://cdn.test/back.jpg")))],
            sizes: [ProductSize(name: "xs", isInStock: true)]
        )
        let service = ProductsServiceImplementation(repository: StubProductsRepository(products: [response]))
        
        let products = try await service.fetchProducts()
        
        var description = AttributedString("RUN")
        description.inlinePresentationIntent = .stronglyEmphasized
        let expected = Product(
            id: 1,
            title: "Speed Leggings",
            description: description,
            type: "Womens Leggings",
            colourName: "Black/Grey",
            colours: ColourParser.colours(in: "Black/Grey"),
            baseColourNames: ["black", "grey"],
            fit: "Slim",
            price: Price(amount: 50, currencyCode: "GBP"),
            isInStock: true,
            labels: [.goingFast],
            gender: ["f"],
            featuredImage: featuredImage,
            featuredImageCreatedAt: Date(timeIntervalSince1970: 1_649_254_794),
            images: [featuredImage, ImageReference(url: try #require(URL(string: "https://cdn.test/back.jpg")))],
            sizes: [ProductSize(name: "xs", isInStock: true)]
        )
        #expect(products == [expected])
    }
    
    @Test func passesStaleFlagAndFetchDateThrough() async throws {
        let fetchedAt = Date(timeIntervalSince1970: 1_700_000_000)
        let snapshot = ProductsSnapshot(
            products: [ProductResponse(id: 1, title: "Socks", isInStock: true)],
            fetchedAt: fetchedAt,
            isStale: true
        )
        let service = ProductsServiceImplementation(repository: StubProductsRepository(result: .success(snapshot)))
        
        let loaded = try await service.loadProducts(forceRefresh: false)
        
        #expect(loaded.isStale)
        #expect(loaded.fetchedAt == fetchedAt)
        #expect(loaded.products.map(\.id) == [1])
    }
    
    @Test(arguments: [true, false])
    func forwardsForceRefreshToRepository(forceRefresh: Bool) async throws {
        let received = Mutex<[Bool]>([])
        let repository = StubProductsRepository(
            result: .success(ProductsSnapshot(products: [], fetchedAt: .distantPast)),
            onFetch: { flag in received.withLock { $0.append(flag) } }
        )
        
        _ = try await ProductsServiceImplementation(repository: repository).loadProducts(forceRefresh: forceRefresh)
        
        #expect(received.withLock { $0 } == [forceRefresh])
    }
    
    @Test func fetchProductsConvenienceDoesNotForceRefresh() async throws {
        let received = Mutex<[Bool]>([])
        let repository = StubProductsRepository(
            result: .success(ProductsSnapshot(products: [], fetchedAt: .distantPast)),
            onFetch: { flag in received.withLock { $0.append(flag) } }
        )
        
        _ = try await ProductsServiceImplementation(repository: repository).fetchProducts()
        
        #expect(received.withLock { $0 } == [false])
    }
    
    @Test(arguments: [nil, "", "<p> </p>"])
    func mapsMissingOrEmptyDescriptionToNil(html: String?) async throws {
        let response = ProductResponse(id: 1, title: "Socks", descriptionHTML: html, isInStock: true)
        let service = ProductsServiceImplementation(repository: StubProductsRepository(products: [response]))
        
        let product = try #require(try await service.fetchProducts().first)
        
        #expect(product.description == nil)
    }
    
    @Test func mapsMissingColourToNoSwatches() async throws {
        let response = ProductResponse(id: 1, title: "Socks", isInStock: true)
        let service = ProductsServiceImplementation(repository: StubProductsRepository(products: [response]))
        
        let product = try #require(try await service.fetchProducts().first)
        
        #expect(product.colourName == nil)
        #expect(product.colours.isEmpty)
        #expect(product.baseColourNames.isEmpty)
    }
    
    @Test(arguments: [
        URLError.Code.notConnectedToInternet,
        .networkConnectionLost,
        .dataNotAllowed,
        .internationalRoamingOff,
        .timedOut,
    ])
    func mapsConnectivityFailuresToOffline(code: URLError.Code) async {
        let repository = StubProductsRepository(result: .failure(.transport(URLError(code))))
        let service = ProductsServiceImplementation(repository: repository)
        
        await #expect(throws: ProductsServiceError.offline) {
            try await service.fetchProducts()
        }
    }
    
    @Test(arguments: [
        ProductsRepositoryError.transport(URLError(.badServerResponse)),
        .invalidResponse,
        .unexpectedStatusCode(500),
        .malformedPayload,
    ])
    func mapsOtherFailuresToUnavailable(error: ProductsRepositoryError) async {
        let service = ProductsServiceImplementation(repository: StubProductsRepository(result: .failure(error)))
        
        await #expect(throws: ProductsServiceError.unavailable) {
            try await service.fetchProducts()
        }
    }
}
