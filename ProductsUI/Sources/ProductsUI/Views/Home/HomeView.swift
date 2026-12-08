import ProductsServiceInterface
import SwiftUI

struct HomeView: View {
    var viewModel: HomeViewModel
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(viewModel.greeting)
                            .font(.largeTitle.bold())
                            .accessibilityAddTraits(.isHeader)
                        Text("Here's what's new for you today.")
                            .foregroundStyle(.secondary)
                    }
                    .containerMargins()
                    content
                }
                .padding(.vertical)
            }
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: Product.self) { product in
                ProductDetailView(product: product)
            }
        }
        .task {
            await viewModel.loadIfNeeded()
        }
    }
    
    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView("Loading Your Picks")
                .frame(maxWidth: .infinity)
        case .failed(let error):
            ErrorStateView(error: error, retry: viewModel.retry)
        case .loaded(let content):
            ProductRow(title: "Recent Purchases", emptyMessage: "No purchases yet.", products: content.purchases)
            ProductRow(title: "Suggested for You", emptyMessage: "No suggestions yet.", products: content.suggestions)
        }
    }
}
