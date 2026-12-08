import SwiftUI
import Playgrounds
import ProductsServiceInterface
import Shared

// 12:55

struct ContentView: View {
    var productsService: any ProductsService
    @State private var products: [Product] = []
    
    var body: some View {
        List(products) { product in
            Text(product.title)
        }
        .task {
            products = (try? await productsService.fetchProducts()) ?? []
        }
    }
}

#if LOCAL
#Preview {
    ContentView(productsService: LocalDependencies().productsService)
}
#endif

#Playground {
    _ = 1 + 2
}
