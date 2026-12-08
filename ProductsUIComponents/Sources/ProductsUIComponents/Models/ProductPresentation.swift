import Foundation
import ProductsServiceInterface
import Shared
import SwiftUI

public struct ProductPresentation {
    public var title: String
    public var priceText: String?
    public var colourText: String?
    public var colours: [Color]
    public var stockText: String
    public var isInStock: Bool
    public var labels: [String]
    
    public init(product: Product, locale: Locale = .current) {
        title = product.title
        priceText = product.price.map { $0.amount.formatted(.currency(code: $0.currencyCode).locale(locale)) }
        colourText = product.colourName
        colours = product.colours
        isInStock = product.isInStock
        stockText = product.isInStock ? "In stock" : "Out of stock"
        labels = product.labels.map(Self.displayName(for:))
    }
    
    public var accessibilityLabel: String {
        ([title, priceText, colourText, stockText].compactMap(\.self) + labels).joined(separator: ", ")
    }
    
    public static func displayName(for label: ProductLabel) -> String {
        label.rawValue.replacing("-", with: " ").capitalized
    }
    
    public static func displayName(forColour colour: String) -> String {
        colour.capitalized
    }
}
