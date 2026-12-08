@testable import SettingsUI
import SharedUI
import Testing

@MainActor
struct SettingsViewModelTests {
    @Test(arguments: [
        ("1.0", "7", "1.0 (7)"),
        ("2.1", nil, "2.1"),
        (nil, "7", "Unknown"),
        (nil, nil, "Unknown"),
    ] as [(String?, String?, String)])
    func describesTheVersion(version: String?, build: String?, expected: String) {
        let viewModel = SettingsViewModel(profile: UserProfile(), version: version, build: build)
        
        #expect(viewModel.versionText == expected)
    }
    
    @Test func readsTheVersionFromABundleDictionary() {
        let viewModel = SettingsViewModel(
            profile: UserProfile(),
            infoDictionary: ["CFBundleShortVersionString": "1.0", "CFBundleVersion": "3"]
        )
        
        #expect(viewModel.versionText == "1.0 (3)")
    }
}
