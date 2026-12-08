import ProductsServiceInterface

enum LoadState<Value> {
    case idle
    case loading
    case loaded(Value)
    case failed(ProductsServiceError)
    
    var value: Value? {
        guard case .loaded(let value) = self else { return nil }
        return value
    }
}

extension LoadState: Equatable where Value: Equatable {}
