import SharedUI
import SwiftUI

public struct SettingsView: View {
    var viewModel: SettingsViewModel
    
    public init(viewModel: SettingsViewModel) {
        self.viewModel = viewModel
    }
    
    public var body: some View {
        @Bindable var profile = viewModel.profile
        NavigationStack {
            Form {
                Section {
                    TextField("Display Name", text: $profile.displayName)
                        .textContentType(.name)
                        .submitLabel(.done)
                } header: {
                    Text("Profile")
                } footer: {
                    Text("Shown in the welcome on Home.")
                }
                Section("About") {
                    LabeledContent("Version", value: viewModel.versionText)
                }
            }
            .navigationTitle("Settings")
        }
    }
}

#if DEBUG

#Preview {
    SettingsView(viewModel: SettingsViewModel(profile: UserProfile(), version: "1.0", build: "1"))
}
#endif
