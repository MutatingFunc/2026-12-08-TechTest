#if DEBUG
import SwiftUI

#Preview("Card with Alt Text") {
    NavigationStack {
        ProductLink(product: PreviewFixtures.product)
            .frame(width: 180)
    }
}

#Preview("Section") {
    NavigationStack {
        ProductSection(title: "Recent Purchases", emptyMessage: "No purchases yet.", state: .loaded(PreviewFixtures.products)) {}
    }
}

#Preview("Section Error") {
    ProductSection(title: "Suggested for You", emptyMessage: "No suggestions yet.", state: .failed(.offline)) {}
}
#endif
