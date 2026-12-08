import ProductsServiceInterface
import RecentPurchasesUI
import SharedUI
import SuggestionsUI
import SwiftUI

public struct HomeView<Destination: View>: View {
    var viewModel: HomeViewModel
    var destination: (Product) -> Destination
    
    public init(viewModel: HomeViewModel, @ViewBuilder destination: @escaping (Product) -> Destination) {
        self.viewModel = viewModel
        self.destination = destination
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
                    RecentPurchasesSection(viewModel: viewModel.recentPurchases, retry: viewModel.retry)
                    SuggestionsSection(viewModel: viewModel.suggestions, retry: viewModel.retry)
                }
                .padding(.vertical)
            }
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: Product.self, destination: destination)
        }
        .task {
            await viewModel.loadIfNeeded()
        }
    }
}

#if DEBUG
import ProductsUIComponents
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
    ) { product in
        Text(product.title)
    }
}
#endif
