import SwiftUI

public struct ProductsCommands: Commands {
    @FocusedValue(\.rootViewModel) private var rootViewModel
    
    public init() {}
    
    public var body: some Commands {
        CommandMenu("Navigate") {
            ForEach(AppTab.allCases, id: \.self) { tab in
                Button(tab.title, systemImage: tab.systemImage) {
                    rootViewModel?.select(tab)
                }
                .keyboardShortcut(tab.keyboardShortcut)
                .disabled(rootViewModel == nil)
            }
            Divider()
            Button("Search Products", systemImage: "magnifyingglass") {
                rootViewModel?.focusSearch()
            }
            .keyboardShortcut("f")
            .disabled(rootViewModel == nil)
        }
    }
}
