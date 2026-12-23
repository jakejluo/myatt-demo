import SwiftUI

struct BillAndPayView: View {
    @EnvironmentObject private var appState: AppState
    @State private var showingPaymentSheet = false
    @State private var showingBreakdownExpanded = true

    var body: some View {
        VStack(spacing: 0) {
            topBar

            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    balanceHeroCard
                    autoPayCard
                    billBreakdownCard
                    paymentHistoryCard
                }
                .padding(.horizontal, ATTTheme.horizontalPadding)
                .padding(.top, 16)
                .padding(.bottom, 28)
            }
        }
        .background(ATTTheme.surfaceBackground)
        .sheet(isPresented: $showingPaymentSheet) {
            MakePaymentSheet()
                .environmentObject(appState)
        }
    }

    private var topBar: some View {
        HStack {
            Text("Bill & Pay")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(ATTTheme.textPrimary)
            Spacer()
            Text("Acct •••• 5678")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(ATTTheme.textSecondary)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(ATTTheme.innerRowBackground)
                .clipShape(Capsule())
        }
        .padding(.horizontal, ATTTheme.horizontalPadding)
        .padding(.vertical, 12)
        .background(Color.white)
        .overlay(alignment: .bottom) {
            Divider()
        }
    }

    private var balanceHeroCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("CURRENT WIRELESS BALANCE")
                        .attSectionHeader()
                    Text("Billing cycle: Jul 15 – Aug 14")
                        .font(.system(size: 12))
                        .foregroundColor(ATTTheme.textTertiary)
                }
                Spacer()
                if appState.currentBalance <= 0.001 {
                    Label("Paid", systemImage: "checkmark.seal.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(ATTTheme.successGreen)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(ATTTheme.successGreenBg)
                        .clipShape(Capsule())
                } else {
                    Text(appState.dueDateLabel)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(ATTTheme.attActionBlue)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(ATTTheme.attBlue.opacity(0.12))
                        .clipShape(Capsule())
                }
            }

            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text("$")
                    .font(.system(size: 22, weight: .bold))
                    .baselineOffset(12)
                Text(String(format: "%.2f", appState.currentBalance))
                    .font(.system(size: 38, weight: .bold))
                    .monospacedDigit()
            }
            .foregroundColor(ATTTheme.textPrimary)

            Button {
                showingPaymentSheet = true
            } label: {
                Text(appState.currentBalance <= 0.001 ? "Make an extra payment" : "Make a payment")
            }
            .buttonStyle(ATTPrimaryButtonStyle())
            .accessibilityIdentifier("bill_make_payment_button")
        }
        .attCard()
    }

    private var autoPayCard: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(ATTTheme.attBlue.opacity(0.12))
                    .frame(width: 42, height: 42)
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(ATTTheme.attActionBlue)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("AutoPay & Paperless")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(ATTTheme.textPrimary)
                Text(appState.isAutoPayEnabled ? "Saving $10/mo per line • \(appState.selectedPaymentMethod)" : "Enroll to save $10/mo per line")
                    .font(.system(size: 12))
                    .foregroundColor(ATTTheme.textSecondary)
            }

            Spacer()

            Toggle("", isOn: $appState.isAutoPayEnabled)
                .labelsHidden()
                .tint(ATTTheme.attActionBlue)
        }
        .attCard(padding: 15)
    }

    private var billBreakdownCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showingBreakdownExpanded.toggle()
                }
            } label: {
                HStack {
                    Text("Current statement breakdown")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(ATTTheme.textPrimary)
                    Spacer()
                    Image(systemName: showingBreakdownExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(ATTTheme.textSecondary)
                }
            }
            .buttonStyle(.plain)

            if showingBreakdownExpanded {
                VStack(spacing: 12) {
                    ForEach(appState.billItems) { item in
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.title)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(ATTTheme.textPrimary)
                                Text(item.subtitle)
                                    .font(.system(size: 12))
                                    .foregroundColor(ATTTheme.textSecondary)
                            }
                            Spacer()
                            Text(item.isCredit ? "-\(abs(item.amount).attCurrency)" : item.amount.attCurrency)
                                .font(.system(size: 14, weight: .semibold))
                                .monospacedDigit()
                                .foregroundColor(item.isCredit ? ATTTheme.successGreen : ATTTheme.textPrimary)
                        }
                    }

                    Divider()

                    HStack {
                        Text("Total monthly charges")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(ATTTheme.textPrimary)
                        Spacer()
                        Text("$109.00")
                            .font(.system(size: 16, weight: .bold))
                            .monospacedDigit()
                            .foregroundColor(ATTTheme.textPrimary)
                    }
                }
            }
        }
        .attCard()
    }

    private var paymentHistoryCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Recent payments")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(ATTTheme.textPrimary)

            VStack(spacing: 12) {
                ForEach(appState.paymentHistory) { record in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(record.dateLabel)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(ATTTheme.textPrimary)
                            Text("\(record.methodLabel) • #\(record.confirmationNumber)")
                                .font(.system(size: 12))
                                .foregroundColor(ATTTheme.textSecondary)
                        }
                        Spacer()
                        Text(record.amount.attCurrency)
                            .font(.system(size: 14, weight: .bold))
                            .monospacedDigit()
                            .foregroundColor(ATTTheme.successGreen)
                    }
                    if record.id != appState.paymentHistory.last?.id {
                        Divider()
                    }
                }
            }
        }
        .attCard()
    }
}

struct MakePaymentSheet: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var paymentSubmitted = false

    private let methods = ["Visa •••• 4242", "Checking •••• 8891", "Apple Pay"]

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                if paymentSubmitted {
                    VStack(spacing: 14) {
                        Spacer()
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 56))
                            .foregroundColor(ATTTheme.successGreen)
                        Text("Payment confirmed")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(ATTTheme.textPrimary)
                        Text("Thank you, \(appState.customerFirstName). Your wireless balance is now \(appState.currentBalance.attCurrency).")
                            .font(.system(size: 15))
                            .multilineTextAlignment(.center)
                            .foregroundColor(ATTTheme.textSecondary)
                            .padding(.horizontal, 24)
                        Spacer()
                        Button("Done") { dismiss() }
                            .buttonStyle(ATTPrimaryButtonStyle())
                    }
                    .padding(20)
                } else {
                    VStack(alignment: .leading, spacing: 16) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("PAYMENT AMOUNT")
                                .attSectionHeader()
                            Text(max(appState.currentBalance, 109.00).attCurrency)
                                .font(.system(size: 34, weight: .bold))
                                .monospacedDigit()
                                .foregroundColor(ATTTheme.textPrimary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .attCard()

                        VStack(alignment: .leading, spacing: 10) {
                            Text("PAYMENT METHOD")
                                .attSectionHeader()

                            ForEach(methods, id: \.self) { method in
                                Button {
                                    appState.selectedPaymentMethod = method
                                } label: {
                                    HStack {
                                        Image(systemName: appState.selectedPaymentMethod == method ? "largecircle.fill.circle" : "circle")
                                            .foregroundColor(ATTTheme.attActionBlue)
                                        Text(method)
                                            .font(.system(size: 15, weight: .medium))
                                            .foregroundColor(ATTTheme.textPrimary)
                                        Spacer()
                                    }
                                    .padding(13)
                                    .background(ATTTheme.innerRowBackground)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .attCard()

                        Spacer()

                        Button {
                            appState.makePayment(amount: max(appState.currentBalance, 109.00))
                            withAnimation { paymentSubmitted = true }
                        } label: {
                            Text("Submit payment")
                        }
                        .buttonStyle(ATTPrimaryButtonStyle())
                    }
                    .padding(16)
                }
            }
            .background(ATTTheme.surfaceBackground)
            .navigationTitle("Make a payment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                        .foregroundColor(ATTTheme.attActionBlue)
                }
            }
        }
    }
}
