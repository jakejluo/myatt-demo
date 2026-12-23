import Foundation

/// Pure pricing calculator for the Wireless Plan & Device Upgrade Checkout flow.
struct UpgradePricingSummary: Equatable {
    let planMonthlyPrice: Double
    let deviceInstallment: Double
    let autoPayDiscount: Double
    let tradeInCredit: Double
    let estimatedTaxesAndFees: Double
    let monthlyTotal: Double
}

enum UpgradePricingEngine {
    static let standardDeviceInstallment: Double = 27.78
    static let autoPayMonthlyDiscount: Double = 10.00
    static let eligibleTradeInMonthlyCredit: Double = 27.78
    static let estimatedTaxesAndFees: Double = 5.42

    static func calculate(
        planMonthlyPrice: Double,
        deviceInstallment: Double = standardDeviceInstallment,
        includeAutoPay: Bool,
        includeTradeInPromo: Bool
    ) -> UpgradePricingSummary {
        let autoPayCredit = includeAutoPay ? autoPayMonthlyDiscount : 0.0
        let tradeInCredit = includeTradeInPromo ? eligibleTradeInMonthlyCredit : 0.0
        let subtotal = planMonthlyPrice + deviceInstallment + estimatedTaxesAndFees
        let totalCredits = autoPayCredit + tradeInCredit
        let monthlyTotal = max(0.0, (subtotal - totalCredits).rounded(toPlaces: 2))

        return UpgradePricingSummary(
            planMonthlyPrice: planMonthlyPrice,
            deviceInstallment: deviceInstallment,
            autoPayDiscount: autoPayCredit,
            tradeInCredit: tradeInCredit,
            estimatedTaxesAndFees: estimatedTaxesAndFees,
            monthlyTotal: monthlyTotal
        )
    }
}
