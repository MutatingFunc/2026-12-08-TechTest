import ProductsServiceInterface
import SnapshotTesting
import SwiftUI
import Testing
@testable import ProductsUIComponents

@MainActor
struct ProductCardSnapshotTests {
    @Test
    func productCardLight() {
        let view = ProductCard(product: TestProducts.speedLeggings)
            .frame(width: 180)
            .padding()
        assertSnapshot(of: UIHostingController(rootView: view), as: .image(on: .iPhone13))
    }
    
    @Test
    func productCardDark() {
        let view = ProductCard(product: TestProducts.speedLeggings)
            .frame(width: 180)
            .padding()
            .environment(\.colorScheme, .dark)
        assertSnapshot(of: UIHostingController(rootView: view), as: .image(on: .iPhone13), named: "dark")
    }

    @Test func productCardAccessibilitySize() {
        let view = ProductCard(product: TestProducts.speedLeggings)
            .frame(width: 280)
            .padding()
            .environment(\.dynamicTypeSize, .accessibility2)
        assertSnapshot(of: view, as: .image(layout: .sizeThatFits), named: "accessibility2")
    }
}
