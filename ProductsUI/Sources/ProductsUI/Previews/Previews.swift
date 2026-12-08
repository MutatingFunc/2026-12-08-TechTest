#if DEBUG
import ProductsServiceInterface
import ProductsServiceMocks
import ProductsUIComponents
import SwiftUI

#Preview("Products") {
    ProductsView(viewModel: ProductsViewModel(service: MockProductsService(result: .success(PreviewFixtures.products))))
}

#Preview("Detail with Alt Text") {
    NavigationStack {
        ProductDetailView(product: PreviewFixtures.product)
    }
}

#Preview("Offline") {
    ProductsView(viewModel: ProductsViewModel(service: MockProductsService(result: .failure(.offline))))
}
#endif
