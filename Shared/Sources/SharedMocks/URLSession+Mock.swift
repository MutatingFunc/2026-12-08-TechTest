#if DEBUG
import Foundation

extension URLSession {
    public static func mock(stubbing protocols: [StubURLProtocol.Type]) -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = protocols.map { $0 as AnyClass } + (configuration.protocolClasses ?? [])
        return URLSession(configuration: configuration)
    }
}
#endif
