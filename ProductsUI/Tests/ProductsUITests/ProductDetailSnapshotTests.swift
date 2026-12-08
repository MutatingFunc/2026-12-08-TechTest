import ProductsUIComponents
import SnapshotTesting
import SwiftUI
import Testing
@testable import ProductsUI

@MainActor
struct ProductDetailSnapshotTests {
    private let layout = SwiftUISnapshotLayout.device(config: .iPhone13)
    
    @Test func detail() {
        let view = NavigationStack {
            ProductDetailView(product: SnapshotProducts.speedLeggings)
        }
        assertSnapshot(of: view, as: .image(layout: layout))
        assertSnapshot(of: view.environment(\.colorScheme, .dark), as: .image(layout: layout), named: "dark")
        assertSnapshot(of: view.environment(\.dynamicTypeSize, .accessibility2), as: .image(layout: layout), named: "accessibility2")
    }
}
