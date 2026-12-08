import Foundation
import Observation
import ProductsServiceInterface

@MainActor
@Observable
final class ProductDetailViewModel {
    let product: Product
    let presentation: ProductPresentation
    let imageURLs: [URL?]
    let sizes: [SizePresentation]
    
    init(product: Product) {
        self.product = product
        presentation = ProductPresentation(product: product)
        var seen = Set<URL>()
        let urls = ([product.featuredImageURL].compactMap(\.self) + product.imageURLs).filter { seen.insert($0).inserted }
        imageURLs = urls.isEmpty ? [nil] : urls
        sizes = product.sizes.map(SizePresentation.init)
    }
    
    var description: AttributedString? {
        product.description
    }
}
