import XCTest

final class MyATTDemoUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testUpgradeCheckoutCalculatesCreditsAndConfirmsOnCompactScreen() throws {
        let app = XCUIApplication()
        app.launch()

        // Open Upgrade Checkout from Home
        let upgradeButton = app.buttons["home_upgrade_device_button"]
        XCTAssertTrue(upgradeButton.waitForExistence(timeout: 5))
        Thread.sleep(forTimeInterval: 0.8)
        upgradeButton.tap()

        // Toggle AutoPay and Trade-In Promo Credit
        let autoPaySwitch = app.switches["toggle_autopay"]
        XCTAssertTrue(autoPaySwitch.waitForExistence(timeout: 5))
        Thread.sleep(forTimeInterval: 0.8)
        autoPaySwitch.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap()
        Thread.sleep(forTimeInterval: 0.8)

        let tradeInSwitch = app.switches["toggle_tradein"]
        XCTAssertTrue(tradeInSwitch.waitForExistence(timeout: 5))
        tradeInSwitch.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap()
        Thread.sleep(forTimeInterval: 1.0)

        // Verify monthly total reflects both credits subtracted ($81.41/mo)
        let footerTotal = app.staticTexts["footer_monthly_total"]
        XCTAssertTrue(footerTotal.waitForExistence(timeout: 3))
        XCTAssertEqual(footerTotal.label, "$81.41/mo")

        // Verify Confirm upgrade button is visible within screen bounds & hittable
        let confirmButton = app.buttons["confirm_upgrade_button"]
        XCTAssertTrue(confirmButton.waitForExistence(timeout: 3))
        let windowFrame = app.windows.element(boundBy: 0).frame
        XCTAssertTrue(
            confirmButton.frame.maxY <= windowFrame.maxY + 1.0,
            "Confirm upgrade CTA clipped off-screen: button maxY=\(confirmButton.frame.maxY), window maxY=\(windowFrame.maxY)"
        )
        XCTAssertTrue(confirmButton.isHittable)

        let checkoutShot = XCTAttachment(screenshot: app.screenshot())
        checkoutShot.name = "after_upgrade_checkout"
        checkoutShot.lifetime = .keepAlways
        add(checkoutShot)

        // Complete checkout
        confirmButton.tap()
        let confirmedTitle = app.staticTexts["upgrade_confirmed_title"]
        XCTAssertTrue(confirmedTitle.waitForExistence(timeout: 5))
        Thread.sleep(forTimeInterval: 1.2)

        let confirmedShot = XCTAttachment(screenshot: app.screenshot())
        confirmedShot.name = "after_upgrade_confirmed"
        confirmedShot.lifetime = .keepAlways
        add(confirmedShot)
    }

    func testCaptureAllPrimaryScreensTour() throws {
        let app = XCUIApplication()
        app.launch()

        func capture(_ name: String) {
            let attachment = XCTAttachment(screenshot: app.screenshot())
            attachment.name = name
            attachment.lifetime = .keepAlways
            add(attachment)
        }

        // 1. Account Home
        XCTAssertTrue(app.buttons["home_make_payment_button"].waitForExistence(timeout: 5))
        Thread.sleep(forTimeInterval: 1.0)
        capture("01_account_home")

        // 2. Bill & Pay
        app.buttons["tab_bill_&_pay"].tap()
        XCTAssertTrue(app.buttons["bill_make_payment_button"].waitForExistence(timeout: 3))
        Thread.sleep(forTimeInterval: 1.0)
        capture("02_bill_and_pay")

        // 3. Shop
        app.buttons["tab_shop"].tap()
        XCTAssertTrue(app.buttons["shop_review_upgrade_button"].waitForExistence(timeout: 3))
        Thread.sleep(forTimeInterval: 1.0)
        capture("03_shop")

        // 4. Support & Network Health
        app.buttons["tab_support"].tap()
        XCTAssertTrue(app.buttons["support_run_diagnostic_button"].waitForExistence(timeout: 3))
        Thread.sleep(forTimeInterval: 0.8)
        app.buttons["support_run_diagnostic_button"].tap()
        Thread.sleep(forTimeInterval: 1.2)
        capture("04_support_network")

        // 5. Upgrade Checkout
        app.buttons["tab_shop"].tap()
        app.buttons["shop_review_upgrade_button"].tap()
        XCTAssertTrue(app.switches["toggle_autopay"].waitForExistence(timeout: 3))
        app.switches["toggle_autopay"].coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap()
        Thread.sleep(forTimeInterval: 0.6)
        app.switches["toggle_tradein"].coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap()
        Thread.sleep(forTimeInterval: 1.0)
        capture("05_upgrade_checkout")
    }
}
