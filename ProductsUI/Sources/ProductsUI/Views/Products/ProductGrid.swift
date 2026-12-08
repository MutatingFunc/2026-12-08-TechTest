import ProductsServiceInterface
import ProductsUIComponents
import SharedUI
import SwiftUI

struct ProductGrid: View {
    private static let maximumMinimumCardWidth = 300.0
    
    var products: [Product]
    
    @ScaledMetric(relativeTo: .body) private var minimumCardWidth = 160
    @ScaledMetric(relativeTo: .body) private var spacing = 16
    
    var body: some View {
        ScrollView {
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: min(minimumCardWidth, Self.maximumMinimumCardWidth)), spacing: spacing, alignment: .top)],
                spacing: spacing * 1.5
            ) {
                ForEach(products) { product in
                    ProductLink(product: product)
                }
            }
            .bp_contentMargins(for: .container, edges: .horizontal)
            .bp_contentMargins(for: .container, edges: .vertical)
        }
    }
}
