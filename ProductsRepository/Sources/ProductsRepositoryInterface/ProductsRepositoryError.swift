import Foundation

public enum ProductsRepositoryError: Error, Equatable, Sendable {
    case transport(URLError)
    case invalidResponse
    case unexpectedStatusCode(Int)
    case malformedPayload
}
