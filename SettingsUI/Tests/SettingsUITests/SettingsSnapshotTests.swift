import SettingsUI
import SharedUI
import SnapshotTesting
import SwiftUI
import Testing

@MainActor
struct SettingsSnapshotTests {
    private let layout = SwiftUISnapshotLayout.device(config: .iPhone13)
    
    @Test func settings() {
        let profile = UserProfile()
        profile.displayName = "Alex"
        let view = SettingsView(viewModel: SettingsViewModel(profile: profile, version: "1.0", build: "42"))
        assertSnapshot(of: view, as: .image(layout: layout))
        assertSnapshot(of: view.environment(\.colorScheme, .dark), as: .image(layout: layout), named: "dark")
    }
}
