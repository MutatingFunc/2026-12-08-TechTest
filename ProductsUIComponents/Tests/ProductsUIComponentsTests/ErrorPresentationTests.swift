import ProductsServiceInterface
@testable import ProductsUIComponents
import Testing

struct ErrorPresentationTests {
    @Test func distinguishesOfflineFromUnavailable() {
        let offline = ErrorPresentation(ProductsServiceError.offline)
        let unavailable = ErrorPresentation(ProductsServiceError.unavailable)
        
        #expect(offline.title == "You're Offline")
        #expect(offline.systemImage == "wifi.slash")
        #expect(unavailable.title == "Products Unavailable")
        #expect(unavailable.systemImage == "exclamationmark.triangle")
    }
}
