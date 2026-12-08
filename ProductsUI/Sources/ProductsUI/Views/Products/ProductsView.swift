import ProductsServiceInterface
import SwiftUI

struct ProductsView: View {
    @Bindable var viewModel: ProductsViewModel
    
    @SceneStorage("products.searchText") private var storedSearchText = ""
    @SceneStorage("products.filter") private var storedFilter = Data()
    
    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Products")
                .searchable(text: $viewModel.searchText, isPresented: $viewModel.isSearchPresented, prompt: "Title, type or colour")
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        ProductFilterMenu(viewModel: viewModel)
                    }
                }
                .navigationDestination(for: Product.self) { product in
                    ProductDetailView(product: product)
                }
        }
        .onAppear {
            viewModel.searchText = storedSearchText
            viewModel.restoreFilter(from: storedFilter)
        }
        .task {
            await viewModel.loadIfNeeded()
        }
        .onChange(of: viewModel.searchText) {
            storedSearchText = viewModel.searchText
        }
        .onChange(of: viewModel.filter) {
            storedFilter = ProductFilter.encoded(viewModel.filter)
            AccessibilityNotification.Announcement(viewModel.resultsSummary).post()
        }
    }
    
    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView("Loading Products")
        case .failed(let error):
            ErrorStateView(error: error, retry: viewModel.retry)
        case .loaded:
            if let emptyState = viewModel.emptyState {
                ProductsEmptyStateView(emptyState: emptyState, clearFilters: viewModel.clearFilters)
            } else {
                ProductGrid(products: viewModel.visibleProducts)
                    .refreshable {
                        await viewModel.refresh()
                    }
            }
        }
    }
}
