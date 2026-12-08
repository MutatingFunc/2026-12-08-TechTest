import ProductsServiceInterface
import SwiftUI

struct ProductCard: View {
    var product: Product
    
    var body: some View {
        let presentation = ProductPresentation(product: product)
        VStack(alignment: .leading, spacing: 6) {
            ProductImage(image: product.featuredImage)
            Text(presentation.title)
                .font(.subheadline.weight(.semibold))
                .lineLimit(2, reservesSpace: true)
                .multilineTextAlignment(.leading)
            if let priceText = presentation.priceText {
                Text(priceText)
                    .font(.subheadline)
                    .monospacedDigit()
            }
            if !presentation.colours.isEmpty || presentation.colourText != nil {
                ColourSwatches(colours: presentation.colours, text: presentation.colourText)
            }
            if !presentation.isInStock {
                Label(presentation.stockText, systemImage: "xmark.circle")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if !presentation.labels.isEmpty {
                LabelChips(labels: presentation.labels)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(.rect)
    }
}
