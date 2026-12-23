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
        // 85.99 + 27.78 + 5.42 = 119.19
        XCTAssertEqual(summary.monthlyTotal, 119.19, accuracy: 0.001)
        XCTAssertEqual(summary.autoPayDiscount, 0.0, accuracy: 0.001)
        XCTAssertEqual(summary.tradeInCredit, 0.0, accuracy: 0.001)
    }

    func testAutoPayDiscountSubtractsTenDollars() {
        let summary = UpgradePricingEngine.calculate(
            planMonthlyPrice: 85.99,
            deviceInstallment: 27.78,
            includeAutoPay: true,
            includeTradeInPromo: false
        )
        // 119.19 - 10.00 = 109.19
        XCTAssertEqual(summary.monthlyTotal, 109.19, accuracy: 0.001)
    }

    func testAutoPayAndTradeInPromoSubtractBothCredits() {
        let summary = UpgradePricingEngine.calculate(
            planMonthlyPrice: 85.99,
            deviceInstallment: 27.78,
            includeAutoPay: true,
            includeTradeInPromo: true
        )
        // 119.19 - 10.00 - 27.78 = 81.41
        XCTAssertEqual(summary.monthlyTotal, 81.41, accuracy: 0.001)
    }
}
