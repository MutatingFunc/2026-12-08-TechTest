import SwiftUI

public struct ColourSwatches: View {
    var colours: [Color]
    var text: String?
    
    @ScaledMetric(relativeTo: .caption) private var diameter = 12
    
    public init(colours: [Color], text: String?) {
        self.colours = colours
        self.text = text
    }
    
    public var body: some View {
        HStack(spacing: 4) {
            HStack(spacing: -diameter / 4) {
                ForEach(colours.indices, id: \.self) { index in
                    Circle()
                        .fill(colours[index])
                        .strokeBorder(.primary.opacity(0.35), lineWidth: 1)
                        .frame(width: diameter, height: diameter)
                }
            }
            .accessibilityHidden(true)
            if let text {
                Text(text)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
    }
}
