import Foundation
import ProductsRepositoryInterface
import ProductsServiceInterface

public struct ProductsServiceImplementation: ProductsService {
    private let repository: any ProductsRepository
    
    public init(repository: any ProductsRepository) {
        self.repository = repository
    }
    
    public func fetchProducts() async throws(ProductsServiceError) -> [Product] {
        do {
            return try await repository.fetchProducts().map(Product.init)
        } catch {
            throw ProductsServiceError(error)
        }
    }
}

extension Product {
    init(_ response: ProductResponse) {
        let description = response.descriptionHTML.map(HTMLRenderer.render)
        self.init(
            id: response.id,
            title: response.title,
            description: description?.characters.isEmpty == false ? description : nil,
            type: response.type,
            colourName: response.colour,
            colours: response.colour.map(ColourParser.colours(in:)) ?? [],
            baseColourNames: response.colour.map(ColourParser.baseColourNames(in:)) ?? [],
            fit: response.fit,
            price: response.price,
            isInStock: response.isInStock,
            labels: response.labels,
            gender: response.gender,
            featuredImageURL: response.featuredImageURL,
            featuredImageCreatedAt: response.featuredImageCreatedAt,
            imageURLs: response.imageURLs,
            sizes: response.sizes
        )
    }
}

extension ProductsServiceError {
    private static let connectivityCodes: Set<URLError.Code> = [
        .notConnectedToInternet,
        .networkConnectionLost,
        .dataNotAllowed,
        .internationalRoamingOff,
        .timedOut,
    ]
    
    init(_ error: ProductsRepositoryError) {
        switch error {
        case .transport(let urlError) where Self.connectivityCodes.contains(urlError.code):
            self = .offline
        case _:
            self = .unavailable
        }
    }
}
