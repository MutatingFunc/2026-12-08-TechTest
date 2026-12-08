import SwiftUI

struct ProductsEmptyStateView: View {
    var emptyState: ProductsEmptyState
    var clearFilters: () -> ()
    
    var body: some View {
        switch emptyState {
        case .noProducts:
            ContentUnavailableView(
                "No Products",
                systemImage: "hanger",
                description: Text("Check back soon for new arrivals.")
            )
        case .noSearchResults(let query):
            ContentUnavailableView.search(text: query)
        case .noFilterResults:
            ContentUnavailableView {
                Label("No Matching Products", systemImage: "line.3.horizontal.decrease.circle")
            } description: {
                Text("Try removing some filters.")
            } actions: {
                Button("Clear Filters", action: clearFilters)
                    .buttonStyle(.borderedProminent)
            }
        }
    }
}
