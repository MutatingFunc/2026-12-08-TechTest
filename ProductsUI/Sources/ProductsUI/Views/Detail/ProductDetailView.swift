import ProductsServiceInterface
import ProductsUIComponents
import SharedUI
import SwiftUI

public struct ProductDetailView: View {
    @State private var viewModel: ProductDetailViewModel
    
    @ScaledMetric(relativeTo: .body) private var sizeChipWidth = 56
    
    public init(product: Product) {
        _viewModel = State(initialValue: ProductDetailViewModel(product: product))
    }
    
    public var body: some View {
        let presentation = viewModel.presentation
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                imageCarousel
                VStack(alignment: .leading, spacing: 8) {
                    Text(presentation.title)
                        .font(.title.bold())
                        .accessibilityAddTraits(.isHeader)
                    if let priceText = presentation.priceText {
                        Text(priceText)
                            .font(.title3)
                            .monospacedDigit()
                    }
                    ColourSwatches(colours: presentation.colours, text: presentation.colourText)
                    Label(presentation.stockText, systemImage: presentation.isInStock ? "checkmark.circle" : "xmark.circle")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    LabelChips(labels: presentation.labels)
                }
                .bp_contentMargins(for: .container, edges: .horizontal)
                if !viewModel.sizes.isEmpty {
                    sizesSection
                        .bp_contentMargins(for: .container, edges: .horizontal)
                }
                if let description = viewModel.description {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Description")
                            .font(.headline)
                            .accessibilityAddTraits(.isHeader)
                        Text(description)
                            .font(.body)
                    }
                    .bp_contentMargins(for: .container, edges: .horizontal)
                }
            }
            .bp_contentMargins(for: .container, edges: .bottom)
        }
        .navigationTitle(presentation.title)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var imageCarousel: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 8) {
                ForEach(viewModel.images, id: \.self) { image in
                    ProductImage(image: image)
                        .containerRelativeFrame(.horizontal) { length, _ in min(length, 520) }
                }
            }
            .scrollTargetLayout()
            .bp_contentMargins(for: .container, edges: .horizontal)
        }
        .scrollTargetBehavior(.viewAligned)
        .scrollIndicators(.hidden)
    }
    
    private var sizesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Sizes")
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: sizeChipWidth), spacing: 8)], alignment: .leading, spacing: 8) {
                ForEach(viewModel.sizes) { size in
                    Text(size.name)
                        .font(.subheadline.weight(.medium))
                        .strikethrough(!size.isInStock)
                        .foregroundStyle(size.isInStock ? .primary : .secondary)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(.fill.tertiary, in: .rect(cornerRadius: 8))
                        .accessibilityLabel(size.accessibilityLabel)
                }
            }
        }
    }
}
