import SwiftUI

public struct StaleDataBanner: View {
    var fetchedAt: Date
    var retry: () async -> ()
    
    public init(fetchedAt: Date, retry: @escaping () async -> ()) {
        self.fetchedAt = fetchedAt
        self.retry = retry
    }
    
    private var message: String {
        "Offline. Showing products saved \(fetchedAt.formatted(.relative(presentation: .named)))."
    }
    
    public var body: some View {
        HStack(spacing: 12) {
            Label(message, systemImage: "wifi.slash")
                .font(.footnote)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button("Retry") {
                Task { await retry() }
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
        }
        .padding(12)
        .background(.thinMaterial, in: .rect(cornerRadius: 12))
        .onAppear {
            AccessibilityNotification.Announcement(message).post()
        }
    }
}

#if DEBUG
#Preview {
    StaleDataBanner(fetchedAt: .now.addingTimeInterval(-600)) {}
        .scenePadding(.horizontal)
}
#endif
