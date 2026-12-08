#if DEBUG
import Foundation

public struct StubResponse: Sendable {
    public var statusCode: Int
    public var body: @Sendable () throws -> Data
    
    public init(statusCode: Int = 200, body: @escaping @Sendable () throws -> Data) {
        self.statusCode = statusCode
        self.body = body
    }
}
#endif
