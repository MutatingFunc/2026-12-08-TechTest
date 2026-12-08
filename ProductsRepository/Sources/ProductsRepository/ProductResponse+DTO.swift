import Foundation
import ProductsRepositoryInterface
import Shared

extension ProductResponse {
    init(_ dto: ProductDTO) {
        self.init(
            id: dto.id,
            title: dto.title,
            descriptionHTML: dto.description,
            type: dto.type,
            colour: dto.colour,
            fit: dto.fit,
            // The API omits a currency; its prices are always in pounds sterling.
            price: dto.price.map { Price(amount: $0, currencyCode: "GBP") },
            isInStock: dto.inStock,
            labels: (dto.labels ?? []).map(ProductLabel.init(rawValue:)),
            gender: dto.gender ?? [],
            featuredImage: dto.featuredMedia?.image,
            featuredImageCreatedAt: dto.featuredMedia?.createdAt,
            images: (dto.media ?? []).compactMap(\.image),
            sizes: (dto.availableSizes ?? []).compactMap { try? $0.result.get() }.map {
                ProductSize(name: $0.size, isInStock: $0.inStock)
            }
        )
    }
}

extension MediaDTO {
    var image: ImageReference? {
        imageURL.map { ImageReference(url: $0, altText: alt) }
    }
    
    private var imageURL: URL? {
        guard let src,
              let url = URL(string: src),
              let scheme = url.scheme?.lowercased(),
              ["http", "https"].contains(scheme),
              url.host() != nil
        else { return nil }
        return url
    }
}
