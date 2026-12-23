import SwiftUI

struct RootTabView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch appState.selectedTab {
                case .account:
                    AccountHomeView()
                case .billPay:
                    BillAndPayView()
                case .shop:
                    ShopAndUpgradeView()
                case .support:
                    SupportNetworkView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            attTabBar
        }
        .background(Color.white.ignoresSafeArea(edges: .top))
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .sheet(isPresented: $appState.presentingUpgradeCheckout) {
            PlanUpgradeCheckoutView()
                .environmentObject(appState)
        }
    }

    private var attTabBar: some View {
        VStack(spacing: 0) {
            Divider()
                .background(ATTTheme.cardBorder)

            HStack(spacing: 0) {
                ForEach(AppState.Tab.allCases, id: \.self) { tab in
                    let isSelected = appState.selectedTab == tab
                    Button {
                        withAnimation(.easeInOut(duration: 0.16)) {
                            appState.selectedTab = tab
                        }
                    } label: {
                        VStack(spacing: 4) {
                            ZStack {
                                if tab == .account && isSelected {
                                    ATTGlobeIcon(size: 22, color: ATTTheme.attBlue)
                                } else {
                                    Image(systemName: isSelected ? tab.selectedIconName : tab.iconName)
                                        .font(.system(size: 20, weight: isSelected ? .bold : .regular))
                                        .foregroundColor(isSelected ? ATTTheme.attActionBlue : ATTTheme.textSecondary)
                                }
                            }
                            .frame(height: 24)

                            Text(tab.title)
                                .font(.system(size: 11, weight: isSelected ? .semibold : .regular))
                                .foregroundColor(isSelected ? ATTTheme.attActionBlue : ATTTheme.textSecondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 8)
                        .padding(.bottom, 4)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("tab_\(tab.title.lowercased().replacingOccurrences(of: " ", with: "_"))")
                }
            }
            .background(Color.white)
        }
        .background(Color.white.ignoresSafeArea(edges: .bottom))
    }
}
