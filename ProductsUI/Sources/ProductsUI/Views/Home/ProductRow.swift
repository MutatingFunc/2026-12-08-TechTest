import ProductsServiceInterface
import SwiftUI

struct ProductRow: View {
    var title: String
    var emptyMessage: String
    var products: [Product]
    
    @ScaledMetric(relativeTo: .body) private var cardWidth = 160
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
                .containerMargins()
            if products.isEmpty {
                Text(emptyMessage)
                    .foregroundStyle(.secondary)
                    .containerMargins()
            } else {
                ScrollView(.horizontal) {
                    LazyHStack(alignment: .top, spacing: 16) {
                        ForEach(products) { product in
                            ProductLink(product: product)
                                .frame(width: min(cardWidth, 300))
                        }
                    }
                    .containerMargins()
                }
                .scrollIndicators(.hidden)
            }
        }
    }
}
