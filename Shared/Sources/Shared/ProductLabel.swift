public struct ProductLabel: RawRepresentable, Hashable, Sendable {
    public var rawValue: String
    
    public init(rawValue: String) {
        self.rawValue = rawValue
    }
}

extension ProductLabel {
    public static let new = ProductLabel(rawValue: "new")
    public static let goingFast = ProductLabel(rawValue: "going-fast")
    public static let limitedEdition = ProductLabel(rawValue: "limited-edition")
    public static let popular = ProductLabel(rawValue: "popular")
    public static let recycledNylon = ProductLabel(rawValue: "recycled-nylon")
    public static let recycledPolyester = ProductLabel(rawValue: "recycled-polyester")
}
