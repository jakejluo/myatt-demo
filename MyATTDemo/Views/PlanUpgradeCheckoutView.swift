import SwiftUI

struct PlanUpgradeCheckoutView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var selectedPlanIndex: Int = 0
    @State private var includeAutoPay: Bool = false
    @State private var includeTradeInPromo: Bool = false
    @State private var orderConfirmed: Bool = false
    @State private var confirmationCode: String = "ATT-948271"

    private var selectedPlan: WirelessPlanOption {
        appState.upgradePlans[selectedPlanIndex]
    }

    private var summary: UpgradePricingSummary {
        UpgradePricingEngine.calculate(
            planMonthlyPrice: selectedPlan.monthlyPrice,
            includeAutoPay: includeAutoPay,
            includeTradeInPromo: includeTradeInPromo
        )
    }

    var body: some View {
        NavigationStack {
            Group {
                if orderConfirmed {
                    confirmationView
                } else {
                    checkoutScrollContent
                }
            }
            .background(ATTTheme.surfaceBackground)
            .navigationTitle("Upgrade Checkout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                        .foregroundColor(ATTTheme.attActionBlue)
                }
            }
        }
    }

    private var checkoutScrollContent: some View {
        VStack(alignment: .leading, spacing: 14) {
            selectedDeviceCard
            planPickerCard
            savingsTogglesCard
            priceBreakdownCard

            Button {
                appState.lastUpgradeConfirmation = confirmationCode
                withAnimation(.easeInOut(duration: 0.2)) {
                    orderConfirmed = true
                }
            } label: {
                Text("Confirm upgrade")
            }
            .buttonStyle(ATTPrimaryButtonStyle())
            .accessibilityIdentifier("confirm_upgrade_button")
        }
        .padding(.horizontal, ATTTheme.horizontalPadding)
        .padding(.top, 14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private var selectedDeviceCard: some View {
        HStack(spacing: 14) {
            ATTDeviceIllustration(style: .proTitanium, height: 68)

            VStack(alignment: .leading, spacing: 4) {
                Text("UPGRADING LINE • 555.014.8920")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(0.5)
                    .foregroundColor(ATTTheme.attActionBlue)
                Text("iPhone 17 Pro • 256 GB")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(ATTTheme.textPrimary)
                Text("Natural Titanium • $27.78/mo × 36 mos")
                    .font(.system(size: 13))
                    .foregroundColor(ATTTheme.textSecondary)
            }

            Spacer(minLength: 0)
        }
        .attCard(padding: 14)
    }

    private var planPickerCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("SELECT WIRELESS PLAN")
                .attSectionHeader()

            ForEach(Array(appState.upgradePlans.enumerated()), id: \.element.id) { index, plan in
                let isSelected = index == selectedPlanIndex
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        selectedPlanIndex = index
                    }
                } label: {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
                            .font(.system(size: 19))
                            .foregroundColor(isSelected ? ATTTheme.attActionBlue : ATTTheme.textTertiary)
                            .padding(.top, 1)

                        VStack(alignment: .leading, spacing: 3) {
                            if let badge = plan.badge {
                                Text(badge)
                                    .font(.system(size: 9, weight: .bold))
                                    .tracking(0.5)
                                    .foregroundColor(ATTTheme.attActionBlue)
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 2)
                                    .background(ATTTheme.attBlue.opacity(0.12))
                                    .clipShape(Capsule())
                            }
                            Text(plan.name.replacingOccurrences(of: "AT&T ", with: ""))
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(ATTTheme.textPrimary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)
                            Text(plan.hotspotSummary)
                                .font(.system(size: 12))
                                .foregroundColor(ATTTheme.textSecondary)
                        }

                        Spacer(minLength: 6)

                        Text("\(plan.monthlyPrice.attCurrency)/mo")
                            .font(.system(size: 14, weight: .bold))
                            .monospacedDigit()
                            .fixedSize(horizontal: true, vertical: false)
                            .foregroundColor(ATTTheme.textPrimary)
                    }
                    .padding(12)
                    .background(isSelected ? ATTTheme.attBlue.opacity(0.07) : ATTTheme.innerRowBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(isSelected ? ATTTheme.attActionBlue : Color.clear, lineWidth: 1.25)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .attCard(padding: 14)
    }

    private var savingsTogglesCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("MONTHLY SAVINGS & CREDITS")
                .attSectionHeader()

            Toggle(isOn: $includeAutoPay) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("AutoPay & Paperless Billing")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(ATTTheme.textPrimary)
                    Text("Save $10.00/mo automatically")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(ATTTheme.successGreen)
                }
            }
            .tint(ATTTheme.attActionBlue)
            .accessibilityIdentifier("toggle_autopay")

            Divider()

            Toggle(isOn: $includeTradeInPromo) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Eligible Trade-In Promo Credit")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(ATTTheme.textPrimary)
                    Text("Save $27.78/mo ($1,000 over 36 mos)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(ATTTheme.successGreen)
                }
            }
            .tint(ATTTheme.attActionBlue)
            .accessibilityIdentifier("toggle_tradein")
        }
        .attCard(padding: 14)
    }

    private var priceBreakdownCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("ESTIMATED MONTHLY SUMMARY")
                .attSectionHeader()

            summaryRow(label: selectedPlan.name, value: summary.planMonthlyPrice.attCurrency, isCredit: false)
            summaryRow(label: "iPhone 17 Pro Installment", value: summary.deviceInstallment.attCurrency, isCredit: false)

            if summary.autoPayDiscount > 0 {
                summaryRow(label: "AutoPay & Paperless Credit", value: "-\(summary.autoPayDiscount.attCurrency)", isCredit: true)
            }
            if summary.tradeInCredit > 0 {
                summaryRow(label: "Trade-In Promo Credit", value: "-\(summary.tradeInCredit.attCurrency)", isCredit: true)
            }

            summaryRow(label: "Estimated Taxes & Fees", value: summary.estimatedTaxesAndFees.attCurrency, isCredit: false)

            Divider()

            HStack {
                Text("Estimated Monthly Total")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(ATTTheme.textPrimary)
                Spacer()
                Text("\(summary.monthlyTotal.attCurrency)/mo")
                    .font(.system(size: 18, weight: .bold))
                    .monospacedDigit()
                    .foregroundColor(ATTTheme.attDeepNavy)
                    .accessibilityIdentifier("monthly_total_value")
            }
        }
        .attCard(padding: 14)
    }

    private func summaryRow(label: String, value: String, isCredit: Bool) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 13))
                .foregroundColor(ATTTheme.textSecondary)
            Spacer()
            Text(value)
                .font(.system(size: 13, weight: .semibold))
                .monospacedDigit()
                .foregroundColor(isCredit ? ATTTheme.successGreen : ATTTheme.textPrimary)
        }
    }

    private var stickyCheckoutFooter: some View {
        VStack(spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text("Est. Monthly Total")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(ATTTheme.textSecondary)
                    Text("\(summary.monthlyTotal.attCurrency)/mo")
                        .font(.system(size: 20, weight: .bold))
                        .monospacedDigit()
                        .foregroundColor(ATTTheme.textPrimary)
                        .accessibilityIdentifier("footer_monthly_total")
                }

                Spacer()

                if summary.autoPayDiscount + summary.tradeInCredit > 0 {
                    Text("Saving \((summary.autoPayDiscount + summary.tradeInCredit).attCurrency)/mo")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(ATTTheme.successGreen)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(ATTTheme.successGreenBg)
                        .clipShape(Capsule())
                }
            }

            Button {
                appState.lastUpgradeConfirmation = confirmationCode
                withAnimation(.easeInOut(duration: 0.2)) {
                    orderConfirmed = true
                }
            } label: {
                Text("Confirm upgrade")
            }
            .buttonStyle(ATTPrimaryButtonStyle())
            .accessibilityIdentifier("confirm_upgrade_button")
        }
        .padding(.horizontal, ATTTheme.horizontalPadding)
        .padding(.top, 12)
        .padding(.bottom, 12)
        .background(Color.white)
        .overlay(alignment: .top) {
            Divider()
        }
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: -3)
    }

    private var confirmationView: some View {
        VStack(spacing: 16) {
            Spacer()

            ZStack {
                Circle()
                    .fill(ATTTheme.successGreenBg)
                    .frame(width: 84, height: 84)
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 52))
                    .foregroundColor(ATTTheme.successGreen)
            }

            Text("Upgrade confirmed!")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(ATTTheme.textPrimary)
                .accessibilityIdentifier("upgrade_confirmed_title")

            Text("Your iPhone 17 Pro (256 GB) on \(selectedPlan.name) is reserved for line 555.014.8920.")
                .font(.system(size: 15))
                .multilineTextAlignment(.center)
                .foregroundColor(ATTTheme.textSecondary)
                .padding(.horizontal, 24)

            VStack(spacing: 8) {
                HStack {
                    Text("Order Confirmation")
                        .foregroundColor(ATTTheme.textSecondary)
                    Spacer()
                    Text("#\(confirmationCode)")
                        .fontWeight(.bold)
                        .foregroundColor(ATTTheme.textPrimary)
                }
                HStack {
                    Text("New Monthly Total")
                        .foregroundColor(ATTTheme.textSecondary)
                    Spacer()
                    Text("\(summary.monthlyTotal.attCurrency)/mo")
                        .fontWeight(.bold)
                        .monospacedDigit()
                        .foregroundColor(ATTTheme.attDeepNavy)
                }
            }
            .font(.system(size: 14))
            .attCard(padding: 16)
            .padding(.horizontal, ATTTheme.horizontalPadding)

            Spacer()

            Button("Back to Account") {
                dismiss()
            }
            .buttonStyle(ATTPrimaryButtonStyle())
            .padding(.horizontal, ATTTheme.horizontalPadding)
            .padding(.bottom, 16)
        }
    }
}
