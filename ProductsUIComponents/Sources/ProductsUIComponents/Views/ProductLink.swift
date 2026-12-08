import ProductsServiceInterface
import SwiftUI

public struct ProductLink: View {
    var product: Product
    
    public init(product: Product) {
        self.product = product
    }
    
    public var body: some View {
        let presentation = ProductPresentation(product: product)
        NavigationLink(value: product) {
            ProductCard(product: product)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(presentation.accessibilityLabel)
        }
        .buttonStyle(.plain)
        .accessibilityInputLabels([presentation.title])
    }
}
