import ProductsUIComponents
import SwiftUI

public struct RecentPurchasesSection: View {
    var viewModel: RecentPurchasesViewModel
    var retry: () async -> ()
    
    public init(viewModel: RecentPurchasesViewModel, retry: @escaping () async -> ()) {
        self.viewModel = viewModel
        self.retry = retry
    }
    
    public var body: some View {
        ProductSection(title: "Recent Purchases", emptyMessage: "No purchases yet.", state: viewModel.state, retry: retry)
    }
}

#if DEBUG
import RecentPurchasesServiceMocks

#Preview {
    let viewModel = RecentPurchasesViewModel(service: MockRecentPurchasesService(result: .success(PreviewFixtures.products)))
    NavigationStack {
        RecentPurchasesSection(viewModel: viewModel) { await viewModel.load() }
            .task { await viewModel.load() }
    }
}
#endif
