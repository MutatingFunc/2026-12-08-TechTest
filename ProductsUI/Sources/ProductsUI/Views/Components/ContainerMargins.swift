import SwiftUI

extension View {
    @ViewBuilder
    func containerMargins(_ edges: Edge.Set = .horizontal) -> some View {
        if #available(iOS 27.1, *) {
            contentMargins(for: .container, edges: edges)
        } else {
            padding(edges)
        }
    }
}
