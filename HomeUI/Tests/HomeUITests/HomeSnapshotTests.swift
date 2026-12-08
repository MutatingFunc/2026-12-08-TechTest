import Foundation
import HomeUI
import ProductsServiceInterface
import ProductsServiceMocks
import RecentPurchasesServiceMocks
import SharedUI
import SnapshotTesting
import SuggestionsServiceMocks
import SwiftUI
import Testing

@MainActor
struct HomeSnapshotTests {
    private let layout = SwiftUISnapshotLayout.device(config: .iPhone13)
    
    private static let products = [
        Product(id: 1, title: "Speed Leggings", type: "Womens Leggings", colourName: "Navy", colours: [.indigo], baseColourNames: ["navy"], isInStock: true, labels: [.goingFast]),
        Product(id: 2, title: "Crew Socks", type: "Socks", colourName: "Black", colours: [.black], baseColourNames: ["black"], isInStock: true),
    ]
    
    private func makeViewModel(productsService: (any ProductsService)? = nil) async -> HomeViewModel {
        let profile = UserProfile()
        profile.displayName = "Alex"
        let viewModel = HomeViewModel(
            recentPurchasesService: MockRecentPurchasesService(result: .success(Self.products)),
            suggestionsService: MockSuggestionsService(result: .success(Self.products)),
            profile: profile,
            productsService: productsService
        )
        await viewModel.loadIfNeeded()
        return viewModel
    }
    
    @Test func home() async {
        let view = HomeView(viewModel: await makeViewModel())
        assertSnapshot(of: view, as: .image(layout: layout))
        assertSnapshot(of: view.environment(\.colorScheme, .dark), as: .image(layout: layout), named: "dark")
    }
    
    @Test func homeStale() async {
        let staleService = MockProductsService(loaded: LoadedProducts(
            products: [],
            fetchedAt: .now.addingTimeInterval(-600),
            isStale: true
        ))
        let view = HomeView(viewModel: await makeViewModel(productsService: staleService))
        assertSnapshot(of: view, as: .image(layout: layout))
    }
}
