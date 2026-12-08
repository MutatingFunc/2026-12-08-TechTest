import ProductsServiceInterface
import SnapshotTesting
import SwiftUI
import Testing
@testable import ProductsUIComponents

@MainActor
struct ComponentSnapshotTests {
    @Test func errorStateView() {
        let view = ErrorStateView(error: .offline) {}
            .frame(width: 390, height: 360)
        assertSnapshot(of: view, as: .image(layout: .sizeThatFits))
        assertSnapshot(of: view.environment(\.colorScheme, .dark), as: .image(layout: .sizeThatFits), named: "dark")
    }
    
    @Test func labelChips() {
        let view = LabelChips(labels: ["Going Fast", "New", "Limited Edition"])
            .frame(width: 390)
        assertSnapshot(of: view, as: .image(layout: .sizeThatFits))
        assertSnapshot(of: view.environment(\.colorScheme, .dark), as: .image(layout: .sizeThatFits), named: "dark")
    }
    
    @Test func colourSwatches() {
        let view = ColourSwatches(colours: [.blue, .white, .indigo], text: "Court Blue/White")
            .frame(width: 390)
        assertSnapshot(of: view, as: .image(layout: .sizeThatFits))
        assertSnapshot(of: view.environment(\.colorScheme, .dark), as: .image(layout: .sizeThatFits), named: "dark")
    }
    
    @Test func staleDataBanner() {
        let view = StaleDataBanner(fetchedAt: .now.addingTimeInterval(-600)) {}
            .frame(width: 390)
            .padding()
        assertSnapshot(of: view, as: .image(layout: .sizeThatFits))
        assertSnapshot(of: view.environment(\.colorScheme, .dark), as: .image(layout: .sizeThatFits), named: "dark")
    }
    
    @Test func productSectionLoaded() {
        let view = NavigationStack {
            ProductSection(title: "Recent Purchases", emptyMessage: "No purchases yet.", state: .loaded(TestProducts.all)) {}
        }
        assertSnapshot(of: view, as: .image(layout: .device(config: .iPhone13)))
        assertSnapshot(of: view.environment(\.colorScheme, .dark), as: .image(layout: .device(config: .iPhone13)), named: "dark")
    }
    
    @Test func productSectionEmpty() {
        let view = NavigationStack {
            ProductSection(title: "Suggested for You", emptyMessage: "No suggestions yet.", state: .loaded([])) {}
        }
        assertSnapshot(of: view, as: .image(layout: .device(config: .iPhone13)))
    }
    
    @Test func productSectionFailed() {
        let view = NavigationStack {
            ProductSection(title: "Suggested for You", emptyMessage: "No suggestions yet.", state: .failed(.offline)) {}
        }
        assertSnapshot(of: view, as: .image(layout: .device(config: .iPhone13)))
    }
    
    @Test func productImagePlaceholder() {
        let view = ProductImage(image: nil)
            .frame(width: 160)
            .padding()
        assertSnapshot(of: view, as: .image(layout: .sizeThatFits))
        assertSnapshot(of: view.environment(\.colorScheme, .dark), as: .image(layout: .sizeThatFits), named: "dark")
    }
}
