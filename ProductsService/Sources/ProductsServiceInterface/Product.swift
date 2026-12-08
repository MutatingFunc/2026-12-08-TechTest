import Foundation
import Shared
import SwiftUI

public struct Product: Identifiable, Hashable, Sendable {
    public var id: Int
    public var title: String
    public var description: AttributedString?
    public var type: String?
    public var colourName: String?
    public var colours: [Color]
    public var baseColourNames: [String]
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
        description: AttributedString? = nil,
        type: String? = nil,
        colourName: String? = nil,
        colours: [Color] = [],
        baseColourNames: [String] = [],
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
        self.description = description
        self.type = type
        self.colourName = colourName
        self.colours = colours
        self.baseColourNames = baseColourNames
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
