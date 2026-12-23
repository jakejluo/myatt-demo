import SwiftUI

enum ATTTheme {
    // Official AT&T Brand Palette
    static let attBlue = Color(hex: 0x009FDB)
    static let attBlueMid = Color(hex: 0x0086C9)
    static let attActionBlue = Color(hex: 0x0057B8)
    static let attNavy = Color(hex: 0x00388F)
    static let attDeepNavy = Color(hex: 0x002D72)

    // Surfaces & Borders
    static let surfaceBackground = Color(hex: 0xF2F4F7)
    static let cardBackground = Color.white
    static let innerRowBackground = Color(hex: 0xF5F7FA)
    static let cardBorder = Color(hex: 0xE5E8EC)
    static let divider = Color(hex: 0xE8ECEF)

    // Typography Colors
    static let textPrimary = Color(hex: 0x1D2329)
    static let textSecondary = Color(hex: 0x5A6572)
    static let textTertiary = Color(hex: 0x7A8694)

    // Semantic Status Colors
    static let successGreen = Color(hex: 0x1E7E34)
    static let successGreenBg = Color(hex: 0xE8F5E9)
    static let warningAmber = Color(hex: 0xB45309)
    static let warningAmberBg = Color(hex: 0xFEF3C7)
    static let alertRed = Color(hex: 0xC62828)

    // Geometry
    static let cardCornerRadius: CGFloat = 14
    static let buttonCornerRadius: CGFloat = 8
    static let innerRowCornerRadius: CGFloat = 10
    static let horizontalPadding: CGFloat = 16
}

extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: alpha
        )
    }
}

struct ATTCardStyle: ViewModifier {
    var padding: CGFloat = 18

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(ATTTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: ATTTheme.cardCornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: ATTTheme.cardCornerRadius, style: .continuous)
                    .stroke(ATTTheme.cardBorder, lineWidth: 0.75)
            )
            .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

struct ATTPrimaryButtonStyle: ButtonStyle {
    var isDisabled: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(
                isDisabled
                    ? ATTTheme.attActionBlue.opacity(0.45)
                    : (configuration.isPressed ? ATTTheme.attNavy : ATTTheme.attActionBlue)
            )
            .clipShape(RoundedRectangle(cornerRadius: ATTTheme.buttonCornerRadius, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.99 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct ATTOutlinedButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .foregroundColor(ATTTheme.attActionBlue)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(configuration.isPressed ? ATTTheme.attBlue.opacity(0.08) : Color.white)
            .clipShape(RoundedRectangle(cornerRadius: ATTTheme.buttonCornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: ATTTheme.buttonCornerRadius, style: .continuous)
                    .stroke(ATTTheme.attActionBlue, lineWidth: 1.25)
            )
    }
}

extension View {
    func attCard(padding: CGFloat = 18) -> some View {
        modifier(ATTCardStyle(padding: padding))
    }

    func attSectionHeader() -> some View {
        self
            .font(.system(size: 12, weight: .bold))
            .tracking(0.8)
            .foregroundColor(ATTTheme.textSecondary)
            .textCase(.uppercase)
    }
}
