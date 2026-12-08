import XCTest

final class GymSharkLocalUITests: XCTestCase {
    @MainActor private func launchLocalApp(environment: [String: String] = [:]) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchEnvironment.merge(environment) { _, new in new }
        app.launch()
        return app
    }

    func testBrowseSearchFilterOpenDetailAndReturn() throws {
        throw XCTSkip("Stub — UI tests deferred")
    }

    func testHomeSectionsNavigateToDetail() throws {
        throw XCTSkip("Stub — UI tests deferred")
    }

    func testLoadFailureShowsErrorAndRetryRecovers() throws {
        throw XCTSkip("Stub — UI tests deferred")
    }

    func testTabSwitchingViaKeyboardShortcuts() throws {
        throw XCTSkip("Stub — UI tests deferred")
    }
}
