import UIKit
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

    func testAccountOverviewScrollKeepsStatusBarClear() throws {
        let app = XCUIApplication()
        app.launch()

        let balance = app.staticTexts["109.00"]
        XCTAssertTrue(balance.waitForExistence(timeout: 5))
        let initialBalanceY = balance.frame.midY
        let before = try statusBarSample(screenHeight: app.frame.height)

        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.76))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.37))
        start.press(forDuration: 0.1, thenDragTo: end, withVelocity: .slow, thenHoldForDuration: 0.2)

        XCTAssertTrue(app.buttons["home_make_payment_button"].isHittable)
        XCTAssertGreaterThan(initialBalanceY - balance.frame.midY, 100)
        let after = try statusBarSample(screenHeight: app.frame.height)
        XCTAssertTrue(before == after, "Scrolling Account Overview changed pixels behind the status bar.")
    }

    private func statusBarSample(screenHeight: CGFloat) throws -> Data {
        let screen = try XCTUnwrap(XCUIScreen.main.screenshot().image.cgImage)
        // Sample the status bar background between system indicators.
        let sample = CGRect(x: Double(screen.width) * 0.35, y: 0,
                            width: Double(screen.width) * 0.05, height: 20 * Double(screen.height) / screenHeight)
        let pixels = try XCTUnwrap(screen.cropping(to: sample.integral))
        return try XCTUnwrap(UIImage(cgImage: pixels).pngData())
    }
}
