import Shared

struct SizePresentation: Identifiable, Hashable, Sendable {
    var name: String
    var isInStock: Bool

    var id: String { name }

    var accessibilityLabel: String {
        "\(name), \(isInStock ? "in stock" : "out of stock")"
    }

    init(_ size: ProductSize) {
        name = size.name.uppercased()
        isInStock = size.isInStock
    }
}
