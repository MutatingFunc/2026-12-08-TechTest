import SwiftUI

public enum AppTab: String, CaseIterable, Hashable, Sendable {
    case home
    case products
    case settings
    
    var title: LocalizedStringKey {
        switch self {
        case .home: "Home"
        case .products: "Products"
        case .settings: "Settings"
        }
    }
    
    var systemImage: String {
        switch self {
        case .home: "house"
        case .products: "square.grid.2x2"
        case .settings: "gearshape"
        }
    }
    
    var keyboardShortcut: KeyEquivalent {
        switch self {
        case .home: "1"
        case .products: "2"
        case .settings: "3"
        }
    }
}
