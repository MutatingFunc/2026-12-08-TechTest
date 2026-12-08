import SwiftUI

public enum BackportContentMarginGuide: Sendable {
    case container
}

extension View {
    @ViewBuilder
    public func bp_contentMargins(
        for guide: BackportContentMarginGuide,
        edges: Edge.Set = .all,
        alignment: Alignment? = nil
    ) -> some View {
        if #available(iOS 27.1, *) {
            switch guide {
            case .container:
                contentMargins(for: .container, edges: edges, alignment: alignment)
            }
        } else {
            padding(edges, 8)
        }
    }
}
