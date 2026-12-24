import XCTest
@testable import MajorHackPanel

final class MajorHackPanelTests: XCTestCase {
    func testAgentRegistryHasAll20Agents() {
        XCTAssertEqual(AgentRegistry.allDefaults.count, 20)
        let ids = Set(AgentRegistry.allDefaults.map { $0.id })
        XCTAssertEqual(ids.count, 20)
    }

    func testThemePresetsIncludeCyberRedAndDarkMinimal() {
        XCTAssertTrue(MajorTheme.presets.contains { $0.id == "cyber_red" })
        XCTAssertTrue(MajorTheme.presets.contains { $0.id == "dark_minimal" })
    }

    func testPluginValidatorRejectsForbiddenPermission() {
        let badJSON = "{\"id\":\"p1\",\"name\":\"Test\",\"version\":\"1.0\",\"description\":\"d\",\"author\":\"a\",\"permissions\":[\"root_access\"],\"isEnabled\":true}".data(using: .utf8)!
        switch PluginValidator.validate(jsonData: badJSON) {
        case .success:
            XCTFail("Should reject root_access")
        case .failure:
            XCTAssertTrue(true)
        }
    }

    func testPluginValidatorAcceptsSafeManifest() {
        let okJSON = "{\"id\":\"p2\",\"name\":\"ThemeHelper\",\"version\":\"1.0\",\"description\":\"d\",\"author\":\"a\",\"permissions\":[\"read_themes\"],\"isEnabled\":true}".data(using: .utf8)!
        switch PluginValidator.validate(jsonData: okJSON) {
        case .success(let p):
            XCTAssertEqual(p.name, "ThemeHelper")
        case .failure(let e):
            XCTFail("Unexpected failure: \(e)")
        }
    }

    @MainActor
    func testBackupExportAndRestoreRoundTrip() throws {
        let store = AppStore()
        store.activeThemeID = "dark_minimal"
        let json = try store.exportBackupJSON()
        store.activeThemeID = "cyber_red"
        try store.restoreBackupJSON(json)
        XCTAssertEqual(store.activeThemeID, "dark_minimal")
    }
}
