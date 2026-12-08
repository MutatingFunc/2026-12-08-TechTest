import ProductsServiceInterface
import SwiftUI

struct ProductLink: View {
    var product: Product
    
    var body: some View {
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
