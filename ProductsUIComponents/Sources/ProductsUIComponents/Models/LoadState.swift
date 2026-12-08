import ProductsServiceInterface

public enum LoadState<Value> {
    case idle
    case loading
    case loaded(Value)
    case failed(ProductsServiceError)
    
    public var value: Value? {
        guard case .loaded(let value) = self else { return nil }
        return value
    }
}

extension LoadState: Equatable where Value: Equatable {}
extension LoadState: Sendable where Value: Sendable {}
