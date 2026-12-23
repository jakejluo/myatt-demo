import SwiftUI

struct ShopAndUpgradeView: View {
    @EnvironmentObject private var appState: AppState
    @State private var selectedSegment = "Wireless"

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                discoveryHero

                VStack(alignment: .leading, spacing: 16) {
                    // Featured Upgrade Offer
                    featuredUpgradeCard

                    Text("Shop for \(selectedSegment.lowercased())")
                        .attSectionHeader()
                        .padding(.top, 4)

                    if selectedSegment == "Wireless" {
                        shopCategoryCard(
                            title: "Phones &\ndevices",
                            subtitle: "iPhone 17 Pro, Galaxy S26 & more",
                            style: .proTitanium
                        ) {
                            appState.presentingUpgradeCheckout = true
                        }

                        shopCategoryCard(
                            title: "Wireless\nplans",
                            subtitle: "Unlimited 5G+ plans with hotspot",
                            style: .ultramarine
                        ) {
                            appState.presentingUpgradeCheckout = true
                        }

                        accessoriesCategoryCard
                    } else {
                        shopCategoryCard(
                            title: "AT&T Fiber®\nInternet",
                            subtitle: "Multi-gig speeds up to 5 GIG",
                            style: .fiberGateway
                        ) {
                            appState.selectedTab = .support
                        }
                    }
                }
                .padding(.horizontal, ATTTheme.horizontalPadding)
                .padding(.top, 18)
                .padding(.bottom, 28)
            }
        }
        .background(ATTTheme.surfaceBackground)
    }

    private var discoveryHero: some View {
        ZStack {
            ATTWaveHeaderBackground()

            // Subtle orbital arc accents (matches MyAT&T Shop hero reference)
            GeometryReader { geo in
                Circle()
                    .stroke(Color.white.opacity(0.18), lineWidth: 1)
                    .frame(width: geo.size.width * 1.1, height: geo.size.width * 1.1)
                    .position(x: geo.size.width * 0.5, y: geo.size.height * 0.85)
            }

            VStack(spacing: 14) {
                HStack {
                    Text("Shop")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    HStack(spacing: 16) {
                        Image(systemName: "tag")
                        Image(systemName: "cart")
                        Image(systemName: "magnifyingglass")
                    }
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(.white)
                }

                VStack(spacing: 6) {
                    Text("DISCOVER AT&T")
                        .font(.system(size: 11, weight: .bold))
                        .tracking(1.2)
                        .foregroundColor(.white.opacity(0.88))

                    Text("Your connection to\neverything")
                        .font(.system(size: 25, weight: .bold))
                        .multilineTextAlignment(.center)
                        .foregroundColor(.white)
                }
                .padding(.top, 4)

                HStack(spacing: 12) {
                    heroPill("Wireless")
                    heroPill("Internet")
                }

                HStack(spacing: 6) {
                    Image(systemName: "storefront")
                        .font(.system(size: 13, weight: .semibold))
                    Text("Find an AT&T store")
                        .font(.system(size: 13, weight: .semibold))
                }
                .foregroundColor(ATTTheme.attDeepNavy)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.white)
                .clipShape(Capsule())
                .shadow(color: .black.opacity(0.10), radius: 6, x: 0, y: 2)
                .padding(.top, 2)
            }
            .padding(.horizontal, ATTTheme.horizontalPadding)
            .padding(.top, 16)
            .padding(.bottom, 22)
        }
    }

    private func heroPill(_ title: String) -> some View {
        let isSelected = selectedSegment == title
        return Button {
            withAnimation(.easeInOut(duration: 0.16)) {
                selectedSegment = title
            }
        } label: {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(isSelected ? ATTTheme.attDeepNavy : .white)
                .frame(width: 118, height: 38)
                .background(isSelected ? Color.white : Color.white.opacity(0.12))
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(Color.white.opacity(0.85), lineWidth: 1.25)
                )
        }
        .buttonStyle(.plain)
    }

    private var featuredUpgradeCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("UPGRADE ELIGIBLE")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(0.6)
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                        .foregroundColor(ATTTheme.attActionBlue)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(ATTTheme.attBlue.opacity(0.12))
                        .clipShape(Capsule())

                    Text("iPhone 17 Pro on us")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(ATTTheme.textPrimary)

                    Text("Line 555.014.8920 • Up to $1,000 off with eligible trade-in & Unlimited plan.")
                        .font(.system(size: 13))
                        .foregroundColor(ATTTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 4)

                ATTDeviceIllustration(style: .proTitanium, height: 84)
            }

            Button {
                appState.presentingUpgradeCheckout = true
            } label: {
                Text("Review upgrade & checkout")
            }
            .buttonStyle(ATTPrimaryButtonStyle())
            .accessibilityIdentifier("shop_review_upgrade_button")
        }
        .attCard()
    }

    private func shopCategoryCard(
        title: String,
        subtitle: String,
        style: ATTDeviceIllustration.Style,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(title)
                        .font(.system(size: 19, weight: .bold))
                        .foregroundColor(ATTTheme.textPrimary)
                        .multilineTextAlignment(.leading)
                    Text(subtitle)
                        .font(.system(size: 13))
                        .foregroundColor(ATTTheme.textSecondary)
                }

                Spacer()

                ATTDeviceIllustration(style: style, height: 74)
            }
            .attCard(padding: 18)
        }
        .buttonStyle(.plain)
    }

    private var accessoriesCategoryCard: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(ATTTheme.innerRowBackground)
                    .frame(width: 66, height: 66)
                Image(systemName: "headphones")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundColor(ATTTheme.attDeepNavy)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Accessories")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundColor(ATTTheme.textPrimary)
                Text("MagSafe cases, chargers & audio")
                    .font(.system(size: 13))
                    .foregroundColor(ATTTheme.textSecondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(ATTTheme.textSecondary)
        }
        .attCard(padding: 16)
    }
}
