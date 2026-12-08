import Foundation
import Observation
import ProductsServiceInterface
import ProductsUIComponents
import Shared

@MainActor
@Observable
final class ProductDetailViewModel {
    let product: Product
    let presentation: ProductPresentation
    let images: [ImageReference?]
    let sizes: [SizePresentation]
    
    init(product: Product) {
        self.product = product
        presentation = ProductPresentation(product: product)
        var seen = Set<URL>()
        let images = ([product.featuredImage].compactMap(\.self) + product.images).filter { seen.insert($0.url).inserted }
        self.images = images.isEmpty ? [nil] : images
        sizes = product.sizes.map(SizePresentation.init)
    }
    
    var description: AttributedString? {
        product.description
    }
}
