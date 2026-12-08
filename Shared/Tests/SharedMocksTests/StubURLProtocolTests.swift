import Foundation
import SharedMocks
import Testing

private struct StubBodyError: Error {}

private final class FirstStub: StubURLProtocol {
    static let url = URL(string: "https://example.com/first")!
    
    override class func stub(for url: URL) -> StubResponse? {
        guard url == Self.url else { return nil }
        return StubResponse(statusCode: 200) { Data("first".utf8) }
    }
}

private final class SecondStub: StubURLProtocol {
    static let url = URL(string: "https://example.com/second")!
    
    override class func stub(for url: URL) -> StubResponse? {
        guard url == Self.url else { return nil }
        return StubResponse(statusCode: 201) { Data("second".utf8) }
    }
}

private final class FailingStub: StubURLProtocol {
    static let url = URL(string: "https://example.com/failing")!
    
    override class func stub(for url: URL) -> StubResponse? {
        guard url == Self.url else { return nil }
        return StubResponse { throw StubBodyError() }
    }
}

struct StubURLProtocolTests {
    @Test func servesStubbedResponse() async throws {
        let session = URLSession.mock(stubbing: [FirstStub.self])
        
        let (data, response) = try await session.data(from: FirstStub.url)
        
        #expect((response as? HTTPURLResponse)?.statusCode == 200)
        #expect(data == Data("first".utf8))
    }
    
    @Test func doesNotClaimUnstubbedURL() {
        #expect(FirstStub.canInit(with: URLRequest(url: SecondStub.url)) == false)
    }
    
    @Test func composesStubsInOneSession() async throws {
        let session = URLSession.mock(stubbing: [FirstStub.self, SecondStub.self])
        
        let (firstData, _) = try await session.data(from: FirstStub.url)
        let (secondData, secondResponse) = try await session.data(from: SecondStub.url)
        
        #expect(firstData == Data("first".utf8))
        #expect(secondData == Data("second".utf8))
        #expect((secondResponse as? HTTPURLResponse)?.statusCode == 201)
    }
    
    @Test func reportsBodyErrorAsFailure() async {
        let session = URLSession.mock(stubbing: [FailingStub.self])
        
        await #expect(throws: (any Error).self) {
            try await session.data(from: FailingStub.url)
        }
    }
}
