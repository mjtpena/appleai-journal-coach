import XCTest

final class MindJournalAIUITests: XCTestCase {
    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
        app.launch()
    }

    override func tearDownWithError() throws { app = nil }

    func testAppLaunchesWithoutCrash() {
        XCTAssertEqual(app.state, .runningForeground)
    }

    func testSomeUIElementVisible() {
        let exists = app.staticTexts.firstMatch.waitForExistence(timeout: 5)
            || app.buttons.firstMatch.waitForExistence(timeout: 5)
        XCTAssertTrue(exists, "At least one UI element should be visible")
    }

    func testAppStaysRunning() {
        sleep(3)
        XCTAssertEqual(app.state, .runningForeground)
    }
}
