import ProductsServiceInterface
import ProductsUI
import ProductsUIComponents
import RecentPurchasesUI
import SharedUI
import SuggestionsUI
import SwiftUI

public struct HomeView: View {
    var viewModel: HomeViewModel
    
    public init(viewModel: HomeViewModel) {
        self.viewModel = viewModel
    }
    
    public var body: some View {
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
                    .bp_contentMargins(for: .container, edges: .horizontal)
                    if let fetchedAt = viewModel.staleFetchedAt {
                        StaleDataBanner(fetchedAt: fetchedAt, retry: viewModel.retry)
                            .bp_contentMargins(for: .container, edges: .horizontal)
                    }
                    RecentPurchasesSection(viewModel: viewModel.recentPurchases, retry: viewModel.retry)
                    SuggestionsSection(viewModel: viewModel.suggestions, retry: viewModel.retry)
                }
                .bp_contentMargins(for: .container, edges: .vertical)
            }
            .refreshable {
                await viewModel.refresh()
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
}

#if DEBUG
import RecentPurchasesServiceMocks
import SuggestionsServiceMocks

#Preview {
    let profile = UserProfile()
    profile.displayName = "Alex"
    return HomeView(
        viewModel: HomeViewModel(
            recentPurchasesService: MockRecentPurchasesService(result: .success(Array(PreviewFixtures.products.prefix(2)))),
            suggestionsService: MockSuggestionsService(result: .success(Array(PreviewFixtures.products.dropFirst(2)))),
            profile: profile
        )
    )
}
#endif
