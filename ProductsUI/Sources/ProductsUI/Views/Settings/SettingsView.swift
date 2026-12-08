import SwiftUI

struct SettingsView: View {
    var viewModel: SettingsViewModel
    
    var body: some View {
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
