#if DEBUG
import ProductsServiceInterface
import ProductsServiceMocks
import SwiftUI

#Preview("Products") {
    ProductsView(viewModel: PreviewFixtures.rootViewModel().products)
}

#Preview("Home") {
    HomeView(viewModel: PreviewFixtures.rootViewModel().home)
}

#Preview("Detail") {
    NavigationStack {
        ProductDetailView(product: PreviewFixtures.product)
    }
}

#Preview("Root") {
    RootView(
        productsService: MockProductsService.fixture,
        recentPurchasesService: MockRecentPurchasesService.fixture,
        suggestionsService: MockSuggestionsService.fixture
    )
}

#Preview("Offline") {
    ProductsView(viewModel: ProductsViewModel(service: MockProductsService(result: .failure(.offline))))
}
#endif
