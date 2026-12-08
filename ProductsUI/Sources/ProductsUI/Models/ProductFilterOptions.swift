import ProductsServiceInterface

struct ProductFilterOptions: Equatable, Sendable {
    var colours: [String] = []
    var types: [String] = []
    var labels: [String] = []
    
    init(colours: [String] = [], types: [String] = [], labels: [String] = []) {
        self.colours = colours
        self.types = types
        self.labels = labels
    }
    
    init(products: [Product]) {
        colours = Set(products.flatMap(\.baseColourNames)).sorted()
        types = Set(products.compactMap(\.type)).sorted()
        labels = Set(products.flatMap(\.labels).map(\.rawValue)).sorted()
    }
}
