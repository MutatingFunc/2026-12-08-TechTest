import Foundation
import ProductsServiceInterface
@testable import ProductsUI
import Shared
import Testing

@MainActor
struct ProductDetailViewModelTests {
    @Test func listsTheFeaturedImageFirstWithoutDuplicates() throws {
        let featured = try #require(URL(string: "https://cdn.test/featured.jpg"))
        let back = try #require(URL(string: "https://cdn.test/back.jpg"))
        let product = Product(id: 1, title: "Socks", isInStock: true, featuredImageURL: featured, imageURLs: [back, featured])
        
        let viewModel = ProductDetailViewModel(product: product)
        
        #expect(viewModel.imageURLs == [featured, back])
    }
    
    @Test func showsAPlaceholderSlotWithoutImages() {
        let viewModel = ProductDetailViewModel(product: Product(id: 1, title: "Socks", isInStock: true))
        
        #expect(viewModel.imageURLs == [nil])
    }
    
    @Test func describesSizesWithStock() {
        let product = Product(
            id: 1,
            title: "Socks",
            isInStock: true,
            sizes: [ProductSize(name: "s", isInStock: true), ProductSize(name: "m", isInStock: false)]
        )
        
        let viewModel = ProductDetailViewModel(product: product)
        
        #expect(viewModel.sizes.map(\.name) == ["S", "M"])
        #expect(viewModel.sizes.map(\.accessibilityLabel) == ["S, in stock", "M, out of stock"])
    }
    
    @Test func exposesTheRenderedDescription() {
        let description = AttributedString("Run with it")
        let viewModel = ProductDetailViewModel(product: Product(id: 1, title: "Socks", description: description, isInStock: true))
        
        #expect(viewModel.description == description)
    }
}
