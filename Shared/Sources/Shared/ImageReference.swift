import Foundation

public struct ImageReference: Hashable, Sendable {
    public var url: URL
    public var altText: String?
    
    public init(url: URL, altText: String? = nil) {
        self.url = url
        self.altText = altText
    }
}
