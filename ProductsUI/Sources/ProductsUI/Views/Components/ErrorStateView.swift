import ProductsServiceInterface
import SwiftUI

struct ErrorStateView: View {
    var error: ProductsServiceError
    var retry: () async -> ()
    
    var body: some View {
        let presentation = ErrorPresentation(error)
        ContentUnavailableView {
            Label(presentation.title, systemImage: presentation.systemImage)
        } description: {
            Text(presentation.message)
        } actions: {
            Button("Try Again") {
                Task { await retry() }
            }
            .buttonStyle(.borderedProminent)
        }
    }
}
