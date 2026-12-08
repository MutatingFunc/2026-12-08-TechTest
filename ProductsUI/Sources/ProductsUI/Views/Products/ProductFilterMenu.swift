import ProductsUIComponents
import Shared
import SwiftUI

struct ProductFilterMenu: View {
    @Bindable var viewModel: ProductsViewModel
    
    var body: some View {
        Menu {
            Toggle("In Stock Only", systemImage: "shippingbox", isOn: $viewModel.filter.inStockOnly)
            Menu("Colour", systemImage: "paintpalette") {
                ForEach(viewModel.filterOptions.colours, id: \.self) { colour in
                    Toggle(ProductPresentation.displayName(forColour: colour), isOn: $viewModel.filter.colours[contains: colour])
                }
            }
            Menu("Type", systemImage: "tshirt") {
                ForEach(viewModel.filterOptions.types, id: \.self) { type in
                    Toggle(type, isOn: $viewModel.filter.types[contains: type])
                }
            }
            Menu("Labels", systemImage: "tag") {
                ForEach(viewModel.filterOptions.labels, id: \.self) { label in
                    Toggle(ProductPresentation.displayName(for: ProductLabel(rawValue: label)), isOn: $viewModel.filter.labels[contains: label])
                }
            }
            Divider()
            Button("Clear Filters", systemImage: "xmark.circle", role: .destructive) {
                viewModel.clearFilters()
            }
            .disabled(!viewModel.filter.isActive)
        } label: {
            Label(
                "Filter",
                systemImage: viewModel.filter.isActive
                    ? "line.3.horizontal.decrease.circle.fill"
                    : "line.3.horizontal.decrease.circle"
            )
        }
        .menuActionDismissBehavior(.disabled)
        .accessibilityValue(viewModel.filter.isActive ? "\(viewModel.filter.activeCount) active" : "None")
        .disabled(viewModel.state.value == nil)
    }
}
