import ProductsUI
import SwiftUI

@main struct MyApp: App {
    #if LOCAL
    @State private var dependencies = LocalDependencies()
    #else
    @State private var dependencies = LiveDependencies()
    #endif
    
    var body: some Scene {
        WindowGroup {
            RootView(
                productsService: dependencies.productsService,
                recentPurchasesService: dependencies.recentPurchasesService,
                suggestionsService: dependencies.suggestionsService,
                imageSession: dependencies.imageSession
            )
        }
        .commands {
            ProductsCommands()
        }
    }
}
