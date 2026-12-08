import Foundation
import Observation

@MainActor
@Observable
final class SettingsViewModel {
    let profile: UserProfile
    let versionText: String
    
    init(profile: UserProfile, version: String?, build: String?) {
        self.profile = profile
        versionText = switch (version, build) {
        case let (version?, build?): "\(version) (\(build))"
        case let (version?, nil): version
        case _: "Unknown"
        }
    }
    
    convenience init(profile: UserProfile, infoDictionary: [String: Any]? = Bundle.main.infoDictionary) {
        self.init(
            profile: profile,
            version: infoDictionary?["CFBundleShortVersionString"] as? String,
            build: infoDictionary?["CFBundleVersion"] as? String
        )
    }
}
