import ProductsServiceInterface
import SwiftUI

public struct ErrorStateView: View {
    var error: ProductsServiceError
    var retry: () async -> ()
    
    public init(error: ProductsServiceError, retry: @escaping () async -> ()) {
        self.error = error
        self.retry = retry
    }
    
    public var body: some View {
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
