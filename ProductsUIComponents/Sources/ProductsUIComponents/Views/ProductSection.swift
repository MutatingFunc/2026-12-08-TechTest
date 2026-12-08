import ProductsServiceInterface
import SharedUI
import SwiftUI

public struct ProductSection: View {
    var title: String
    var emptyMessage: String
    var state: LoadState<[Product]>
    var retry: () async -> ()
    
    @ScaledMetric(relativeTo: .body) private var cardWidth = 160
    
    public init(title: String, emptyMessage: String, state: LoadState<[Product]>, retry: @escaping () async -> ()) {
        self.title = title
        self.emptyMessage = emptyMessage
        self.state = state
        self.retry = retry
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
                .bp_contentMargins(for: .container, edges: .horizontal)
            switch state {
            case .idle, .loading:
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .accessibilityLabel("Loading \(title)")
            case .failed(let error):
                ErrorStateView(error: error, retry: retry)
            case .loaded(let products) where products.isEmpty:
                Text(emptyMessage)
                    .foregroundStyle(.secondary)
                    .bp_contentMargins(for: .container, edges: .horizontal)
            case .loaded(let products):
                ScrollView(.horizontal) {
                    LazyHStack(alignment: .top, spacing: 16) {
                        ForEach(products) { product in
                            ProductLink(product: product)
                                .frame(width: min(cardWidth, 300))
                        }
                    }
                    .bp_contentMargins(for: .container, edges: .horizontal)
                }
                .scrollIndicators(.hidden)
            }
        }
    }
}
