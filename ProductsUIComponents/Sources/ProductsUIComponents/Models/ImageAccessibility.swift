import Shared

struct ImageAccessibility: Equatable, Sendable {
    var label: String?
    
    var isHidden: Bool {
        label == nil
    }
    
    init(_ image: ImageReference?) {
        label = image?.altText
    }
}
