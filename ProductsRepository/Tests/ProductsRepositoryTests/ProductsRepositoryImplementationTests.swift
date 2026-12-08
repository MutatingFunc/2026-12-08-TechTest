import Foundation
import ProductsRepository
import ProductsRepositoryInterface
import Shared
import SharedMocks
import Testing

struct ProductsRepositoryImplementationTests {
    private let session = URLSession.mock(stubbing: [RepositoryTestStub.self])
    
    private func fetch(from url: URL) async throws(ProductsRepositoryError) -> [ProductResponse] {
        try await ProductsRepositoryImplementation(session: session, url: url, store: .inMemory()).fetchProducts().products
    }
    
    @Test func mapsAllProductFields() async throws {
        let products = try await fetch(from: RepositoryTestStub.fullProductURL)
        let featured = try #require(URL(string: "https://cdn.test/featured.jpg"))
        
        let expected = ProductResponse(
            id: 1,
            title: "Speed Leggings",
            descriptionHTML: "<p>Run with it</p>",
            type: "Womens Leggings",
            colour: "Navy",
            fit: "Slim",
            price: Price(amount: 50, currencyCode: "GBP"),
            isInStock: true,
            labels: [.goingFast, ProductLabel(rawValue: "unannounced-label")],
            gender: ["f", "m"],
            featuredImage: ImageReference(url: featured, altText: "Model wearing navy leggings"),
            featuredImageCreatedAt: Date(timeIntervalSince1970: 1_649_254_794),
            images: [
                ImageReference(url: featured, altText: "Model wearing navy leggings"),
                ImageReference(url: try #require(URL(string: "https://cdn.test/back.jpg"))),
            ],
            sizes: [
                ProductSize(name: "xs", isInStock: true),
                ProductSize(name: "s", isInStock: false),
            ]
        )
        #expect(products == [expected])
    }
    
    @Test func decodesProductWithOnlyRequiredFields() async throws {
        let products = try await fetch(from: RepositoryTestStub.minimalProductURL)
        
        #expect(products == [ProductResponse(id: 2, title: "Crew Socks", isInStock: false)])
    }
    
    @Test func treatsWronglyTypedOptionalFieldsAsMissing() async throws {
        let products = try await fetch(from: RepositoryTestStub.wronglyTypedFieldsURL)
        
        let expected = ProductResponse(
            id: 3,
            title: "Hoodie",
            isInStock: true,
            sizes: [ProductSize(name: "m", isInStock: true)]
        )
        #expect(products == [expected])
    }
    
    @Test func keepsOnlyHTTPImageURLsWithAHost() async throws {
        let product = try #require(try await fetch(from: RepositoryTestStub.invalidImagesURL).first)
        
        #expect(product.featuredImage == nil)
        #expect(product.featuredImageCreatedAt == nil)
        #expect(product.images.map(\.url) == [
            try #require(URL(string: "http://cdn.test/plain.jpg")),
            try #require(URL(string: "https://cdn.test/valid.jpg")),
        ])
    }
    
    @Test func treatsMissingBlankOrWronglyTypedAltTextAsAbsent() async throws {
        let product = try #require(try await fetch(from: RepositoryTestStub.invalidImagesURL).first)
        
        #expect(product.images.map(\.altText) == [nil, nil])
    }
    
    @Test func dropsProductsMissingRequiredFields() async throws {
        let products = try await fetch(from: RepositoryTestStub.missingRequiredFieldsURL)
        
        #expect(products.map(\.id) == [5])
    }
    
    @Test func throwsUnexpectedStatusCode() async {
        await #expect(throws: ProductsRepositoryError.unexpectedStatusCode(500)) {
            try await fetch(from: RepositoryTestStub.serverErrorURL)
        }
    }
    
    @Test func throwsMalformedPayload() async {
        await #expect(throws: ProductsRepositoryError.malformedPayload) {
            try await fetch(from: RepositoryTestStub.undecodableURL)
        }
    }
    
    @Test func wrapsTransportFailure() async throws {
        let error = await #expect(throws: ProductsRepositoryError.self) {
            try await fetch(from: RepositoryTestStub.offlineURL)
        }
        
        guard case .transport(let urlError) = try #require(error) else {
            Issue.record("Expected a transport error, got \(String(describing: error))")
            return
        }
        #expect(urlError.code == .notConnectedToInternet)
    }
}
