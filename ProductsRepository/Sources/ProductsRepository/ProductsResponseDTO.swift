import Foundation

struct ProductsResponseDTO: Decodable {
    var hits: [Lossy<ProductDTO>]
}

struct ProductDTO: Decodable {
    var id: Int
    var title: String
    var inStock: Bool
    var description: String?
    var type: String?
    var colour: String?
    var fit: String?
    var price: Decimal?
    var labels: [String]?
    var gender: [String]?
    var featuredMedia: MediaDTO?
    var media: [MediaDTO]?
    var availableSizes: [Lossy<SizeDTO>]?
    
    private enum CodingKeys: String, CodingKey {
        case id, title, inStock, description, type, colour, fit, price, labels, gender, featuredMedia, media, availableSizes
    }
    
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        inStock = try container.decode(Bool.self, forKey: .inStock)
        description = container.decodeLeniently(String.self, forKey: .description)
        type = container.decodeLeniently(String.self, forKey: .type)
        colour = container.decodeLeniently(String.self, forKey: .colour)
        fit = container.decodeLeniently(String.self, forKey: .fit)
        price = container.decodeLeniently(Decimal.self, forKey: .price)
        labels = container.decodeLeniently([String].self, forKey: .labels)
        gender = container.decodeLeniently([String].self, forKey: .gender)
        featuredMedia = container.decodeLeniently(MediaDTO.self, forKey: .featuredMedia)
        media = container.decodeLeniently([MediaDTO].self, forKey: .media)
        availableSizes = container.decodeLeniently([Lossy<SizeDTO>].self, forKey: .availableSizes)
    }
}

struct MediaDTO: Decodable {
    var src: String?
    var createdAt: Date?
    var alt: String?

    private enum CodingKeys: String, CodingKey {
        case src
        case createdAt = "created_at"
        case alt
    }
    
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        src = container.decodeLeniently(String.self, forKey: .src)
        createdAt = container.decodeLeniently(String.self, forKey: .createdAt)
            .flatMap { try? Date($0, strategy: .iso8601) }
        alt = container.decodeLeniently(String.self, forKey: .alt)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .flatMap { $0.isEmpty ? nil : $0 }
    }
}

struct SizeDTO: Decodable {
    var size: String
    var inStock: Bool
}

struct Lossy<Value: Decodable>: Decodable {
    var result: Result<Value, any Error>
    
    init(from decoder: any Decoder) throws {
        result = Result { try Value(from: decoder) }
    }
}

extension KeyedDecodingContainer {
    func decodeLeniently<Value: Decodable>(_ type: Value.Type, forKey key: Key) -> Value? {
        try? decodeIfPresent(type, forKey: key)
    }
}
