import Foundation
import ProductsServiceInterface

struct ProductFilter: Codable, Hashable, Sendable {
    var colours: Set<String> = []
    var types: Set<String> = []
    var labels: Set<String> = []
    var inStockOnly = false
    
    var activeCount: Int {
        colours.count + types.count + labels.count + (inStockOnly ? 1 : 0)
    }
    
    var isActive: Bool {
        activeCount > 0
    }
    
    func matches(_ product: Product) -> Bool {
        (colours.isEmpty || !colours.isDisjoint(with: product.baseColourNames))
            && (types.isEmpty || product.type.map(types.contains) == true)
            && (labels.isEmpty || !labels.isDisjoint(with: product.labels.map(\.rawValue)))
            && (!inStockOnly || product.isInStock)
    }
    
    static func encoded(_ filter: ProductFilter) -> Data {
        (try? JSONEncoder().encode(filter)) ?? Data()
    }
    
    static func decoded(from data: Data) -> ProductFilter? {
        try? JSONDecoder().decode(ProductFilter.self, from: data)
    }
}

extension Set {
    subscript(contains element: Element) -> Bool {
        get { contains(element) }
        set {
            if newValue {
                insert(element)
            } else {
                remove(element)
            }
        }
    }
}
