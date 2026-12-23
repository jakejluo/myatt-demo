import XCTest
@testable import MyATTDemo

final class UpgradePricingEngineTests: XCTestCase {
    func testBaselineWithoutDiscounts() {
        let summary = UpgradePricingEngine.calculate(
            planMonthlyPrice: 85.99,
            deviceInstallment: 27.78,
            includeAutoPay: false,
            includeTradeInPromo: false
        )
        XCTAssertEqual(summary.monthlyTotal, 119.19, accuracy: 0.001)
    }
}
