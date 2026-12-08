import SwiftUI

public enum AppTab: String, CaseIterable, Hashable, Sendable {
    case home
    case products
    case settings
    
    public var title: LocalizedStringKey {
        switch self {
        case .home: "Home"
        case .products: "Products"
        case .settings: "Settings"
        }
    }
    
    public var systemImage: String {
        switch self {
        case .home: "house"
        case .products: "square.grid.2x2"
        case .settings: "gearshape"
        }
    }
    
    public var keyboardShortcut: KeyEquivalent {
        switch self {
        case .home: "1"
        case .products: "2"
        case .settings: "3"
        }
    }
}
