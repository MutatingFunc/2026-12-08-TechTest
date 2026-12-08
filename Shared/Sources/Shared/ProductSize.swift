public struct ProductSize: Hashable, Sendable {
    public var name: String
    public var isInStock: Bool
    
    public init(name: String, isInStock: Bool) {
        self.name = name
        self.isInStock = isInStock
    }
}
