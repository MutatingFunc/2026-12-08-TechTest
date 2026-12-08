import Shared
import SwiftUI
import UIKit

public struct ProductImage: View {
    static let aspectRatio = 4.0 / 5.0
    
    private enum Phase {
        case loading
        case loaded(UIImage)
        case failed
    }
    
    var image: ImageReference?
    
    @Environment(\.productImageLoader) private var loader
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var phase = Phase.loading
    
    public init(image: ImageReference?) {
        self.image = image
    }
    
    public var body: some View {
        let accessibility = ImageAccessibility(image)
        Color.clear
            .aspectRatio(Self.aspectRatio, contentMode: .fit)
            .overlay {
                switch phase {
                case .loaded(let uiImage):
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                case .loading where image != nil:
                    ProgressView()
                case _:
                    Image(systemName: "hanger")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                }
            }
            .background(.fill.tertiary)
            .clipShape(.rect(cornerRadius: 12))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibility.label.map { Text($0) } ?? Text(verbatim: ""))
            .accessibilityAddTraits(.isImage)
            .accessibilityHidden(accessibility.isHidden)
            .task(id: image?.url) {
                phase = .loading
                let loaded = await loader.image(at: image?.url)
                guard !Task.isCancelled else { return }
                withAnimation(reduceMotion ? nil : .easeIn) {
                    phase = loaded.map(Phase.loaded) ?? .failed
                }
            }
    }
}
