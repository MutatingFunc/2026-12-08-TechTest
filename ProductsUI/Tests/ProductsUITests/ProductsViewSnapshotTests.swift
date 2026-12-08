import Foundation
import ProductsServiceInterface
import ProductsServiceMocks
import SnapshotTesting
import SwiftUI
import Testing
@testable import ProductsUI

@MainActor
struct ProductsViewSnapshotTests {
    private let layout = SwiftUISnapshotLayout.device(config: .iPhone13)
    
    @Test func loaded() async {
        let viewModel = ProductsViewModel(service: MockProductsService(loaded: LoadedProducts(products: SnapshotProducts.all, fetchedAt: .now)))
        await viewModel.loadIfNeeded()
        let view = ProductsView(viewModel: viewModel)
        assertSnapshot(of: view, as: .image(layout: layout))
        assertSnapshot(of: view.environment(\.colorScheme, .dark), as: .image(layout: layout), named: "dark")
    }
    
    @Test func empty() async {
        let viewModel = ProductsViewModel(service: MockProductsService(loaded: LoadedProducts(products: [], fetchedAt: .now)))
        await viewModel.loadIfNeeded()
        let view = ProductsView(viewModel: viewModel)
        assertSnapshot(of: view, as: .image(layout: layout))
        assertSnapshot(of: view.environment(\.colorScheme, .dark), as: .image(layout: layout), named: "dark")
    }
    
    @Test func error() async {
        let viewModel = ProductsViewModel(service: MockProductsService(result: .failure(.offline)))
        await viewModel.loadIfNeeded()
        let view = ProductsView(viewModel: viewModel)
        assertSnapshot(of: view, as: .image(layout: layout))
        assertSnapshot(of: view.environment(\.colorScheme, .dark), as: .image(layout: layout), named: "dark")
    }
    
    @Test func stale() async {
        let viewModel = ProductsViewModel(service: MockProductsService(loaded: LoadedProducts(
            products: SnapshotProducts.all,
            fetchedAt: .now.addingTimeInterval(-600),
            isStale: true
        )))
        await viewModel.loadIfNeeded()
        let view = ProductsView(viewModel: viewModel)
        assertSnapshot(of: view, as: .image(layout: layout))
        assertSnapshot(of: view.environment(\.colorScheme, .dark), as: .image(layout: layout), named: "dark")
    }
}
