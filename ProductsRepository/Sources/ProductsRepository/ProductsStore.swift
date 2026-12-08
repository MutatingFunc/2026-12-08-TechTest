import Foundation
import ProductsRepositoryInterface
import Shared
import SwiftData

@Model
final class CachedProduct {
    var position: Int
    var productID: Int
    var title: String
    var descriptionHTML: String?
    var type: String?
    var colour: String?
    var fit: String?
    var priceAmount: Decimal?
    var priceCurrencyCode: String?
    var isInStock: Bool
    var labels: [String]
    var gender: [String]
    var featuredImage: StoredImage?
    var featuredImageCreatedAt: Date?
    var images: [StoredImage]
    var sizes: [StoredSize]
    
    init(position: Int, _ response: ProductResponse) {
        self.position = position
        productID = response.id
        title = response.title
        descriptionHTML = response.descriptionHTML
        type = response.type
        colour = response.colour
        fit = response.fit
        priceAmount = response.price?.amount
        priceCurrencyCode = response.price?.currencyCode
        isInStock = response.isInStock
        labels = response.labels.map(\.rawValue)
        gender = response.gender
        featuredImage = response.featuredImage.map(StoredImage.init)
        featuredImageCreatedAt = response.featuredImageCreatedAt
        images = response.images.map(StoredImage.init)
        sizes = response.sizes.map(StoredSize.init)
    }
    
    var response: ProductResponse {
        ProductResponse(
            id: productID,
            title: title,
            descriptionHTML: descriptionHTML,
            type: type,
            colour: colour,
            fit: fit,
            price: priceAmount.flatMap { amount in
                priceCurrencyCode.map { Price(amount: amount, currencyCode: $0) }
            },
            isInStock: isInStock,
            labels: labels.map(ProductLabel.init(rawValue:)),
            gender: gender,
            featuredImage: featuredImage?.reference,
            featuredImageCreatedAt: featuredImageCreatedAt,
            images: images.map(\.reference),
            sizes: sizes.map(\.size)
        )
    }
}

@Model
final class FetchMetadata {
    var fetchedAt: Date
    
    init(fetchedAt: Date) {
        self.fetchedAt = fetchedAt
    }
}

struct StoredImage: Codable, Hashable {
    var url: URL
    var altText: String?
    
    init(_ reference: ImageReference) {
        url = reference.url
        altText = reference.altText
    }
    
    var reference: ImageReference {
        ImageReference(url: url, altText: altText)
    }
}

struct StoredSize: Codable, Hashable {
    var name: String
    var isInStock: Bool
    
    init(_ size: ProductSize) {
        name = size.name
        isInStock = size.isInStock
    }
    
    var size: ProductSize {
        ProductSize(name: name, isInStock: isInStock)
    }
}

struct CachedProducts: Sendable {
    var products: [ProductResponse]
    var fetchedAt: Date
}

@ModelActor
public actor ProductsStore {
    public static func persistent() throws -> ProductsStore {
        ProductsStore(modelContainer: try makeContainer(inMemory: false))
    }
    
    public static func inMemory() -> ProductsStore {
        // An in-memory container only fails on an invalid schema, which is a programmer error.
        ProductsStore(modelContainer: try! makeContainer(inMemory: true))
    }
    
    private static func makeContainer(inMemory: Bool) throws -> ModelContainer {
        try ModelContainer(
            for: CachedProduct.self, FetchMetadata.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: inMemory)
        )
    }
    
    func load() throws -> CachedProducts? {
        guard let metadata = try modelContext.fetch(FetchDescriptor<FetchMetadata>()).first else { return nil }
        let products = try modelContext.fetch(FetchDescriptor<CachedProduct>(sortBy: [SortDescriptor(\.position)]))
        return CachedProducts(products: products.map(\.response), fetchedAt: metadata.fetchedAt)
    }
    
    func replace(with products: [ProductResponse], fetchedAt: Date) throws {
        try modelContext.transaction {
            try modelContext.delete(model: CachedProduct.self)
            try modelContext.delete(model: FetchMetadata.self)
            for (position, product) in products.enumerated() {
                modelContext.insert(CachedProduct(position: position, product))
            }
            modelContext.insert(FetchMetadata(fetchedAt: fetchedAt))
        }
    }
}
