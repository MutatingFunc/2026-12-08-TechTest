import ProductsServiceInterface
@testable import ProductsUIComponents
import Testing

struct ErrorPresentationTests {
    @Test(arguments: [
        (ProductsServiceError.offline, "You're Offline", "Check your connection, then try again.", "wifi.slash"),
        (.unavailable, "Products Unavailable", "Something went wrong loading products. Try again in a moment.", "exclamationmark.triangle"),
    ])
    func presentsEachError(error: ProductsServiceError, title: String, message: String, systemImage: String) {
        let presentation = ErrorPresentation(error)
        
        #expect(presentation.title == title)
        #expect(presentation.message == message)
        #expect(presentation.systemImage == systemImage)
    }
}
