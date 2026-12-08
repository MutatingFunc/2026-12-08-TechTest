import SwiftUI

public struct LabelChips: View {
    var labels: [String]
    
    public init(labels: [String]) {
        self.labels = labels
    }
    
    public var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 4) { chips }
            VStack(alignment: .leading, spacing: 4) { chips }
        }
    }
    
    private var chips: some View {
        ForEach(labels, id: \.self) { label in
            Text(label)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.tint)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(.tint.quaternary, in: .capsule)
                .lineLimit(1)
        }
    }
}
