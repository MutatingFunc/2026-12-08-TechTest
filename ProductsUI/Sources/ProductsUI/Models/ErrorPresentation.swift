import ProductsServiceInterface

struct ErrorPresentation: Equatable, Sendable {
    var title: String
    var message: String
    var systemImage: String

    init(_ error: ProductsServiceError) {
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
