import Foundation
import ProductsServiceInterface
import Shared
import SwiftUI

struct ProductPresentation {
    var title: String
    var priceText: String?
    var colourText: String?
    var colours: [Color]
    var stockText: String
    var isInStock: Bool
    var labels: [String]
    
    init(product: Product, locale: Locale = .current) {
        title = product.title
        priceText = product.price.map { $0.amount.formatted(.currency(code: $0.currencyCode).locale(locale)) }
        colourText = product.colourName
        colours = product.colours
        isInStock = product.isInStock
        stockText = product.isInStock ? "In stock" : "Out of stock"
        labels = product.labels.map(Self.displayName(for:))
    }
    
    var accessibilityLabel: String {
        ([title, priceText, colourText, stockText].compactMap(\.self) + labels).joined(separator: ", ")
    }
    
    static func displayName(for label: ProductLabel) -> String {
        label.rawValue.replacing("-", with: " ").capitalized
    }
    
    static func displayName(forColour colour: String) -> String {
        colour.capitalized
    }
}
