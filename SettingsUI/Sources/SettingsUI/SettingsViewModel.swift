import Foundation
import Observation
import SharedUI

@MainActor
@Observable
public final class SettingsViewModel {
    public let profile: UserProfile
    public let versionText: String
    
    public init(profile: UserProfile, version: String?, build: String?) {
        self.profile = profile
        versionText = switch (version, build) {
        case let (version?, build?): "\(version) (\(build))"
        case let (version?, nil): version
        case _: "Unknown"
        }
    }
    
    public convenience init(profile: UserProfile, infoDictionary: [String: Any]? = Bundle.main.infoDictionary) {
        self.init(
            profile: profile,
            version: infoDictionary?["CFBundleShortVersionString"] as? String,
            build: infoDictionary?["CFBundleVersion"] as? String
        )
    }
}
