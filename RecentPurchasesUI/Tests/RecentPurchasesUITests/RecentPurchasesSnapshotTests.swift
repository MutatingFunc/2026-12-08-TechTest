import ProductsServiceInterface
import RecentPurchasesServiceMocks
import RecentPurchasesUI
import SnapshotTesting
import SwiftUI
import Testing

@MainActor
struct RecentPurchasesSnapshotTests {
    private let layout = SwiftUISnapshotLayout.device(config: .iPhone13)
    
    private static let products = [
        Product(id: 1, title: "Speed Leggings", type: "Womens Leggings", colourName: "Navy", colours: [.indigo], baseColourNames: ["navy"], isInStock: true, labels: [.goingFast]),
        Product(id: 2, title: "Crew Socks", type: "Socks", colourName: "Black", colours: [.black], baseColourNames: ["black"], isInStock: true),
    ]
    
    @Test func loaded() async {
        let viewModel = RecentPurchasesViewModel(service: MockRecentPurchasesService(result: .success(Self.products)))
        await viewModel.load()
        let view = NavigationStack { RecentPurchasesSection(viewModel: viewModel) {} }
        assertSnapshot(of: view, as: .image(layout: layout))
        assertSnapshot(of: view.environment(\.colorScheme, .dark), as: .image(layout: layout), named: "dark")
    }
    
    @Test func empty() async {
        let viewModel = RecentPurchasesViewModel(service: MockRecentPurchasesService(result: .success([])))
        await viewModel.load()
        let view = NavigationStack { RecentPurchasesSection(viewModel: viewModel) {} }
        assertSnapshot(of: view, as: .image(layout: layout))
    }
    
    @Test func failed() async {
        let viewModel = RecentPurchasesViewModel(service: MockRecentPurchasesService(result: .failure(.offline)))
        await viewModel.load()
        let view = NavigationStack { RecentPurchasesSection(viewModel: viewModel) {} }
        assertSnapshot(of: view, as: .image(layout: layout))
    }
}
