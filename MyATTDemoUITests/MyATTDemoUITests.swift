import XCTest

final class MyATTDemoUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testAppLaunchesToAccountHome() throws {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.buttons["home_make_payment_button"].waitForExistence(timeout: 5))
    }
}
