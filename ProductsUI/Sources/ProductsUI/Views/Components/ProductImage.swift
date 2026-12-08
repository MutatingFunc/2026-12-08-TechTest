import SwiftUI
import UIKit

struct ProductImage: View {
    static let aspectRatio = 4.0 / 5.0
    
    private enum Phase {
        case loading
        case loaded(UIImage)
        case failed
    }
    
    var url: URL?
    
    @Environment(\.productImageLoader) private var loader
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var phase = Phase.loading
    
    var body: some View {
        Color.clear
            .aspectRatio(Self.aspectRatio, contentMode: .fit)
            .overlay {
                switch phase {
                case .loaded(let image):
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                case .loading where url != nil:
                    ProgressView()
                case _:
                    Image(systemName: "hanger")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                }
            }
            .background(.fill.tertiary)
            .clipShape(.rect(cornerRadius: 12))
            .accessibilityHidden(true)
            .task(id: url) {
                phase = .loading
                let image = await loader.image(at: url)
                guard !Task.isCancelled else { return }
                withAnimation(reduceMotion ? nil : .easeIn) {
                    phase = image.map(Phase.loaded) ?? .failed
                }
            }
    }
}
