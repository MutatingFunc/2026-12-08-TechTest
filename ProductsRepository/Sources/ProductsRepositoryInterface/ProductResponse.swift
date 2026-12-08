import Foundation
import Shared

public struct ProductResponse: Identifiable, Hashable, Sendable {
    public var id: Int
    public var title: String
    public var descriptionHTML: String?
    public var type: String?
    public var colour: String?
    public var fit: String?
    public var price: Price?
    public var isInStock: Bool
    public var labels: [ProductLabel]
    public var gender: [String]
    public var featuredImageURL: URL?
    public var featuredImageCreatedAt: Date?
    public var imageURLs: [URL]
    public var sizes: [ProductSize]
    
    public init(
        id: Int,
        title: String,
        descriptionHTML: String? = nil,
        type: String? = nil,
        colour: String? = nil,
        fit: String? = nil,
        price: Price? = nil,
        isInStock: Bool,
        labels: [ProductLabel] = [],
        gender: [String] = [],
        featuredImageURL: URL? = nil,
        featuredImageCreatedAt: Date? = nil,
        imageURLs: [URL] = [],
        sizes: [ProductSize] = []
    ) {
        self.id = id
        self.title = title
        self.descriptionHTML = descriptionHTML
        self.type = type
        self.colour = colour
        self.fit = fit
        self.price = price
        self.isInStock = isInStock
        self.labels = labels
        self.gender = gender
        self.featuredImageURL = featuredImageURL
        self.featuredImageCreatedAt = featuredImageCreatedAt
        self.imageURLs = imageURLs
        self.sizes = sizes
    }
}
