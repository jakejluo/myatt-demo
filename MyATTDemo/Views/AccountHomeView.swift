import SwiftUI

struct AccountHomeView: View {
    @EnvironmentObject private var appState: AppState
    @State private var showingQuickPaySheet = false
    @State private var showingSupportChat = false

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                waveHeader

                VStack(alignment: .leading, spacing: 20) {
                    // MY PAYMENTS
                    VStack(alignment: .leading, spacing: 10) {
                        Text("My payments")
                            .attSectionHeader()
                            .padding(.horizontal, ATTTheme.horizontalPadding)

                        paymentsCard
                            .padding(.horizontal, ATTTheme.horizontalPadding)
                    }

                    // MY WIRELESS DEVICES
                    VStack(alignment: .leading, spacing: 10) {
                        Text("My wireless devices")
                            .attSectionHeader()
                            .padding(.horizontal, ATTTheme.horizontalPadding)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(appState.lines) { line in
                                    deviceCard(line)
                                        .frame(width: 318)
                                }
                            }
                            .padding(.horizontal, ATTTheme.horizontalPadding)
                            .padding(.bottom, 4)
                        }
                    }

                    // NETWORK HEALTH QUICK STATUS
                    VStack(alignment: .leading, spacing: 10) {
                        Text("AT&T 5G+ & Fiber")
                            .attSectionHeader()
                            .padding(.horizontal, ATTTheme.horizontalPadding)

                        networkQuickCard
                            .padding(.horizontal, ATTTheme.horizontalPadding)
                    }
                }
                .padding(.top, 18)
                .padding(.bottom, 28)
            }
        }
        .clipped()
        .background(ATTTheme.surfaceBackground)
        .sheet(isPresented: $showingQuickPaySheet) {
            MakePaymentSheet()
                .environmentObject(appState)
        }
        .sheet(isPresented: $showingSupportChat) {
            SupportChatSheet()
        }
    }

    private var waveHeader: some View {
        ZStack(alignment: .bottomLeading) {
            ATTWaveHeaderBackground()

            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 16) {
                    HStack(spacing: 7) {
                        ATTGlobeIcon(size: 23, color: .white, stripeColor: ATTTheme.attBlue)
                        Text("myAT&T")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                    }

                    Spacer()

                    Button {
                        appState.presentingUpgradeCheckout = true
                    } label: {
                        Image(systemName: "cart")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .accessibilityIdentifier("header_cart_button")

                    Button {
                        showingSupportChat = true
                    } label: {
                        Image(systemName: "bubble.left.and.bubble.right")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .accessibilityIdentifier("header_chat_button")

                    Button {
                        appState.selectedTab = .shop
                    } label: {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white)
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Good evening,\n\(appState.customerFirstName)")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                        .lineSpacing(1)

                    Text("Updated 2 minutes ago")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.86))
                }
            }
            .padding(.horizontal, ATTTheme.horizontalPadding)
            .padding(.top, 16)
            .padding(.bottom, 20)
        }
        .frame(maxWidth: .infinity)
    }

    private var paymentsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Wireless")
                        .font(.system(size: 19, weight: .bold))
                        .foregroundColor(ATTTheme.textPrimary)
                    Text(appState.accountNumber)
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(ATTTheme.textSecondary)
                }

                Spacer()

                if appState.isAutoPayEnabled {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 10, weight: .bold))
                        Text("AutoPay On")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundColor(ATTTheme.attActionBlue)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(ATTTheme.attBlue.opacity(0.12))
                    .clipShape(Capsule())
                }
            }

            // Currency amount with superscript $
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text("$")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(ATTTheme.textPrimary)
                    .baselineOffset(10)
                Text(String(format: "%.2f", appState.currentBalance))
                    .font(.system(size: 34, weight: .bold))
                    .monospacedDigit()
                    .foregroundColor(ATTTheme.textPrimary)
            }

            if appState.currentBalance <= 0.001 {
                HStack(spacing: 7) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 17))
                        .foregroundColor(ATTTheme.successGreen)
                    Text("You're all set. No payment due.")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(ATTTheme.textSecondary)
                }
            } else {
                Text(appState.dueDateLabel)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(ATTTheme.textSecondary)
            }

            Button {
                showingQuickPaySheet = true
            } label: {
                Text("Make a payment")
            }
            .buttonStyle(ATTPrimaryButtonStyle())
            .accessibilityIdentifier("home_make_payment_button")

            // Inner grouped action rows (exact match to MyAT&T reference)
            VStack(spacing: 0) {
                Button {
                    appState.selectedTab = .billPay
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "doc.text")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(ATTTheme.textPrimary)
                            .frame(width: 22)
                        Text("See bill details")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(ATTTheme.textPrimary)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(ATTTheme.textSecondary)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 13)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                Divider()
                    .padding(.leading, 48)

                Button {
                    appState.selectedTab = .billPay
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "arrow.triangle.2.circlepath.circle")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(ATTTheme.textPrimary)
                            .frame(width: 22)
                        Text(appState.isAutoPayEnabled ? "Manage AutoPay" : "Set up AutoPay")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(ATTTheme.textPrimary)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(ATTTheme.textSecondary)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 13)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .background(ATTTheme.innerRowBackground)
            .clipShape(RoundedRectangle(cornerRadius: ATTTheme.innerRowCornerRadius, style: .continuous))
        }
        .attCard()
    }

    private func deviceCard(_ line: WirelessLine) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(line.ownerName)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(ATTTheme.textPrimary)
                    Text(line.deviceName)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(ATTTheme.textSecondary)
                    Text(line.phoneNumber)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(ATTTheme.textTertiary)

                    if line.upgradeEligible {
                        Text("Upgrade eligible")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(ATTTheme.attActionBlue)
                            .padding(.top, 4)
                    } else {
                        Text("Installment active")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(ATTTheme.textSecondary)
                            .padding(.top, 4)
                    }
                }

                Spacer()

                ATTDeviceIllustration(style: line.deviceStyle, height: 84)
            }

            Button {
                appState.presentingUpgradeCheckout = true
            } label: {
                Text(line.upgradeEligible ? "Upgrade device" : "Manage device")
            }
            .buttonStyle(ATTOutlinedButtonStyle())
            .accessibilityIdentifier(line.upgradeEligible ? "home_upgrade_device_button" : "home_manage_device_\(line.id)")

            // Data usage sub-card (matches MyAT&T reference)
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(String(format: "%.1f GB", line.dataUsedGB))
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(ATTTheme.textPrimary)

                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(Color(hex: 0xDDE3EA))
                                    .frame(height: 6)
                                Capsule()
                                    .fill(ATTTheme.successGreen)
                                    .frame(width: max(20, geo.size.width * min(0.85, line.dataUsedGB / 50.0)), height: 6)
                            }
                        }
                        .frame(height: 6)

                        Text("(\(line.daysLeft) days left) • \(line.dataAllowanceLabel)")
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(ATTTheme.textSecondary)
                    }

                    Spacer(minLength: 8)

                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(ATTTheme.textSecondary)
                }

                Divider()

                Button {
                    appState.presentingUpgradeCheckout = true
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("MANAGE PLAN & ADD-ONS")
                                .font(.system(size: 11, weight: .bold))
                                .tracking(0.5)
                                .foregroundColor(ATTTheme.textPrimary)
                            Text(line.planName)
                                .font(.system(size: 13, weight: .regular))
                                .foregroundColor(ATTTheme.textSecondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(ATTTheme.textSecondary)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(14)
            .background(ATTTheme.innerRowBackground)
            .clipShape(RoundedRectangle(cornerRadius: ATTTheme.innerRowCornerRadius, style: .continuous))
        }
        .attCard(padding: 16)
    }

    private var networkQuickCard: some View {
        Button {
            appState.selectedTab = .support
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(ATTTheme.successGreenBg)
                        .frame(width: 44, height: 44)
                    Image(systemName: "antenna.radiowaves.left.and.right")
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundColor(ATTTheme.successGreen)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text("5G+ Network & Home Fiber")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(ATTTheme.textPrimary)
                    Text("All systems optimal • 412 Mbps down")
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(ATTTheme.textSecondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(ATTTheme.textSecondary)
            }
            .attCard(padding: 14)
        }
        .buttonStyle(.plain)
    }
}
