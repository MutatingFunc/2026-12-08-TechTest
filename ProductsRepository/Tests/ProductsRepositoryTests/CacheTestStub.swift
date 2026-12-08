import Foundation
import SharedMocks
import Synchronization

final class CacheTestEndpoint: Sendable {
    private struct State {
        var requestCount = 0
        var isOffline = false
        var payload = #"{"hits": [{"id": 1, "title": "Speed Leggings", "inStock": true}]}"#
    }
    
    let url = URL(string: "https://cache.test/\(UUID().uuidString)")!
    private let state = Mutex(State())
    
    var requestCount: Int { state.withLock(\.requestCount) }
    
    init() {
        CacheTestStub.register(self)
    }
    
    func setOffline(_ isOffline: Bool) {
        state.withLock { $0.isOffline = isOffline }
    }
    
    func setPayload(_ payload: String) {
        state.withLock { $0.payload = payload }
    }
    
    fileprivate func respond() throws -> Data {
        try state.withLock { state in
            state.requestCount += 1
            if state.isOffline { throw URLError(.notConnectedToInternet) }
            return Data(state.payload.utf8)
        }
    }
}

final class CacheTestStub: StubURLProtocol {
    private static let endpoints = Mutex<[URL: CacheTestEndpoint]>([:])
    
    fileprivate static func register(_ endpoint: CacheTestEndpoint) {
        endpoints.withLock { $0[endpoint.url] = endpoint }
    }
    
    override class func stub(for url: URL) -> StubResponse? {
        guard let endpoint = endpoints.withLock({ $0[url] }) else { return nil }
        return StubResponse { try endpoint.respond() }
    }
}

final class TestClock: Sendable {
    private let current: Mutex<Date>
    
    init(_ start: Date = Date(timeIntervalSince1970: 1_700_000_000)) {
        current = Mutex(start)
    }
    
    var now: Date { current.withLock { $0 } }
    
    func advance(by interval: TimeInterval) {
        current.withLock { $0.addTimeInterval(interval) }
    }
}
