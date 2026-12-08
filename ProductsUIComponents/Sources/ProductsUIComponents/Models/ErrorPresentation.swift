import ProductsServiceInterface

public struct ErrorPresentation: Equatable, Sendable {
    public var title: String
    public var message: String
    public var systemImage: String

    public init(_ error: ProductsServiceError) {
        switch error {
        case .offline:
            title = "You're Offline"
            message = "Check your connection, then try again."
            systemImage = "wifi.slash"
        case .unavailable:
            title = "Products Unavailable"
            message = "Something went wrong loading products. Try again in a moment."
            systemImage = "exclamationmark.triangle"
        }
    }
}
