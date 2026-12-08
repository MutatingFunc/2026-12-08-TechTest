import ProductsUIComponents
import SwiftUI

public struct SuggestionsSection: View {
    var viewModel: SuggestionsViewModel
    var retry: () async -> ()
    
    public init(viewModel: SuggestionsViewModel, retry: @escaping () async -> ()) {
        self.viewModel = viewModel
        self.retry = retry
    }
    
    public var body: some View {
        ProductSection(title: "Suggested for You", emptyMessage: "No suggestions yet.", state: viewModel.state, retry: retry)
    }
}

#if DEBUG
import SuggestionsServiceMocks

#Preview {
    let viewModel = SuggestionsViewModel(service: MockSuggestionsService(result: .success(PreviewFixtures.products)))
    NavigationStack {
        SuggestionsSection(viewModel: viewModel) { await viewModel.load(basedOn: []) }
            .task { await viewModel.load(basedOn: []) }
    }
}
#endif
