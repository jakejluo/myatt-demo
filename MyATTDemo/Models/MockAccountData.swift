import Foundation
import SwiftUI

struct WirelessLine: Identifiable {
    let id: String
    let ownerName: String
    let deviceName: String
    let phoneNumber: String
    let dataUsedGB: Double
    let dataAllowanceLabel: String
    let daysLeft: Int
    let planName: String
    let upgradeEligible: Bool
    let deviceStyle: ATTDeviceIllustration.Style
}

struct BillLineItem: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let amount: Double
    let isCredit: Bool
}

struct PaymentRecord: Identifiable {
    let id = UUID()
    let dateLabel: String
    let methodLabel: String
    let amount: Double
    let confirmationNumber: String
}

struct WirelessPlanOption: Identifiable, Equatable {
    let id: String
    let name: String
    let badge: String?
    let monthlyPrice: Double
    let hotspotSummary: String
    let perksSummary: String
}

@MainActor
final class AppState: ObservableObject {
    @Published var selectedTab: Tab = .account
    @Published var customerFirstName = "Jordan"
    @Published var customerFullName = "Jordan Miller"
    @Published var accountNumber = "0000 1234 5678"
    @Published var currentBalance: Double = 109.00
    @Published var dueDateLabel = "Pay by Aug 8"
    @Published var isAutoPayEnabled: Bool = true
    @Published var selectedPaymentMethod: String = "Visa •••• 4242"

    @Published var lines: [WirelessLine] = [
        WirelessLine(
            id: "line-1",
            ownerName: "Jordan Miller",
            deviceName: "iPhone 17 Pro",
            phoneNumber: "555.014.8920",
            dataUsedGB: 14.8,
            dataAllowanceLabel: "Unlimited 5G+ data",
            daysLeft: 18,
            planName: "AT&T Unlimited Premium® PL",
            upgradeEligible: true,
            deviceStyle: .proTitanium
        ),
        WirelessLine(
            id: "line-2",
            ownerName: "Maya Miller",
            deviceName: "iPhone 17",
            phoneNumber: "555.014.8921",
            dataUsedGB: 6.4,
            dataAllowanceLabel: "Unlimited 5G+ data",
            daysLeft: 18,
            planName: "AT&T Unlimited Extra® EL",
            upgradeEligible: false,
            deviceStyle: .ultramarine
        )
    ]

    @Published var billItems: [BillLineItem] = [
        BillLineItem(title: "AT&T Unlimited Premium® PL", subtitle: "Jordan Miller • 555.014.8920", amount: 85.99, isCredit: false),
        BillLineItem(title: "AT&T Unlimited Extra® EL", subtitle: "Maya Miller • 555.014.8921", amount: 65.99, isCredit: false),
        BillLineItem(title: "iPhone 17 Pro Installment", subtitle: "Installment 12 of 36", amount: 27.78, isCredit: false),
        BillLineItem(title: "AutoPay & Paperless Credit", subtitle: "$10.00/mo × 2 lines", amount: -20.00, isCredit: true),
        BillLineItem(title: "Trade-In Promo Credit", subtitle: "Monthly device credit", amount: -27.78, isCredit: true),
        BillLineItem(title: "Multi-Line & Loyalty Discount", subtitle: "2-line wireless savings", amount: -33.78, isCredit: true),
        BillLineItem(title: "Surcharges, Fees & Taxes", subtitle: "Regulatory & local fees", amount: 10.80, isCredit: false)
    ]

    @Published var paymentHistory: [PaymentRecord] = [
        PaymentRecord(dateLabel: "Jul 8", methodLabel: "AutoPay • Visa •••• 4242", amount: 109.00, confirmationNumber: "ATT-882419"),
        PaymentRecord(dateLabel: "Jun 8", methodLabel: "AutoPay • Visa •••• 4242", amount: 109.00, confirmationNumber: "ATT-841007"),
        PaymentRecord(dateLabel: "May 8", methodLabel: "AutoPay • Visa •••• 4242", amount: 112.40, confirmationNumber: "ATT-799531")
    ]

    @Published var upgradePlans: [WirelessPlanOption] = [
        WirelessPlanOption(
            id: "premium-pl",
            name: "AT&T Unlimited Premium® PL",
            badge: "MOST POPULAR",
            monthlyPrice: 85.99,
            hotspotSummary: "60 GB high-speed hotspot",
            perksSummary: "4K UHD streaming • ActiveArmor℠ Advanced"
        ),
        WirelessPlanOption(
            id: "extra-el",
            name: "AT&T Unlimited Extra® EL",
            badge: nil,
            monthlyPrice: 75.99,
            hotspotSummary: "30 GB high-speed hotspot",
            perksSummary: "75 GB priority data • ActiveArmor℠ Security"
        ),
        WirelessPlanOption(
            id: "starter-sl",
            name: "AT&T Unlimited Starter® SL",
            badge: "VALUE",
            monthlyPrice: 65.99,
            hotspotSummary: "5 GB hotspot data",
            perksSummary: "Unlimited 5G talk, text & data"
        )
    ]

    @Published var presentingUpgradeCheckout: Bool = false
    @Published var lastUpgradeConfirmation: String? = nil

    enum Tab: Int, CaseIterable {
        case account = 0
        case billPay = 1
        case shop = 2
        case support = 3

        var title: String {
            switch self {
            case .account: return "Account"
            case .billPay: return "Bill & Pay"
            case .shop: return "Shop"
            case .support: return "Support"
            }
        }

        var iconName: String {
            switch self {
            case .account: return "person"
            case .billPay: return "doc.text"
            case .shop: return "bag"
            case .support: return "headphones"
            }
        }

        var selectedIconName: String {
            switch self {
            case .account: return "person.fill"
            case .billPay: return "doc.text.fill"
            case .shop: return "bag.fill"
            case .support: return "headphones"
            }
        }
    }

    func makePayment(amount: Double) {
        let applied = min(amount, currentBalance)
        guard applied > 0 else { return }
        currentBalance = max(0, (currentBalance - applied).rounded(toPlaces: 2))
        let conf = "ATT-\(Int.random(in: 900000...999999))"
        paymentHistory.insert(
            PaymentRecord(
                dateLabel: "Today",
                methodLabel: selectedPaymentMethod,
                amount: applied,
                confirmationNumber: conf
            ),
            at: 0
        )
    }
}

extension Double {
    func rounded(toPlaces places: Int) -> Double {
        let divisor = pow(10.0, Double(places))
        return (self * divisor).rounded() / divisor
    }

    var attCurrency: String {
        String(format: "$%.2f", self)
    }
}
