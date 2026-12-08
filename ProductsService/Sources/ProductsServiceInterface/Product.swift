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
    public var featuredImageURL: URL?
    public var featuredImageCreatedAt: Date?
    public var imageURLs: [URL]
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
        featuredImageURL: URL? = nil,
        featuredImageCreatedAt: Date? = nil,
        imageURLs: [URL] = [],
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
        self.featuredImageURL = featuredImageURL
        self.featuredImageCreatedAt = featuredImageCreatedAt
        self.imageURLs = imageURLs
        self.sizes = sizes
    }
}
