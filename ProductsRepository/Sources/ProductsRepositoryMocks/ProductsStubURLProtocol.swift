#if DEBUG
import Foundation
import ProductsRepositoryInterface
import SharedMocks

public final class ProductsStubURLProtocol: StubURLProtocol {
    override public class func stub(for url: URL) -> StubResponse? {
        guard url == ProductsEndpoint.url else { return nil }
        return StubResponse { Data(AlgoliaExamplePayload.json.utf8) }
    }
}
#endif
