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
    public var featuredImage: ImageReference?
    public var featuredImageCreatedAt: Date?
    public var images: [ImageReference]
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
        featuredImage: ImageReference? = nil,
        featuredImageCreatedAt: Date? = nil,
        images: [ImageReference] = [],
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
        self.featuredImage = featuredImage
        self.featuredImageCreatedAt = featuredImageCreatedAt
        self.images = images
        self.sizes = sizes
    }
}
