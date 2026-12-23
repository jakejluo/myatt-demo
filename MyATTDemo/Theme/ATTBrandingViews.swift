import SwiftUI

/// Crisp vector AT&T Globe mark with signature horizontal latitude bands.
struct ATTGlobeIcon: View {
    var size: CGFloat = 24
    var color: Color = ATTTheme.attBlue
    var stripeColor: Color = .white

    var body: some View {
        Canvas { context, canvasSize in
            let rect = CGRect(origin: .zero, size: canvasSize)
            let circlePath = Path(ellipseIn: rect)
            context.clip(to: circlePath)

            // Base sphere fill
            context.fill(circlePath, with: .color(color))

            // Sweeping latitude stripes
            let stripeSpecs: [(yRatio: CGFloat, heightRatio: CGFloat, curveOffset: CGFloat)] = [
                (0.14, 0.085, -0.05),
                (0.32, 0.105, -0.03),
                (0.51, 0.115, 0.02),
                (0.71, 0.095, 0.05),
                (0.87, 0.065, 0.04)
            ]

            for spec in stripeSpecs {
                let y = canvasSize.height * spec.yRatio
                let h = canvasSize.height * spec.heightRatio
                let curve = canvasSize.height * spec.curveOffset
                var path = Path()
                path.move(to: CGPoint(x: -2, y: y))
                path.addQuadCurve(
                    to: CGPoint(x: canvasSize.width + 2, y: y + curve),
                    control: CGPoint(x: canvasSize.width * 0.5, y: y + h * 0.45 + curve)
                )
                path.addLine(to: CGPoint(x: canvasSize.width + 2, y: y + h + curve))
                path.addQuadCurve(
                    to: CGPoint(x: -2, y: y + h),
                    control: CGPoint(x: canvasSize.width * 0.5, y: y + h * 1.35 + curve)
                )
                path.closeSubpath()
                context.fill(path, with: .color(stripeColor.opacity(0.94)))
            }
        }
        .frame(width: size, height: size)
    }
}

/// Official MyAT&T diagonal wave blue header banner (matches att.com & MyAT&T app).
struct ATTWaveHeaderBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [ATTTheme.attBlue, ATTTheme.attBlueMid, ATTTheme.attActionBlue],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height

                // Upper sweeping translucent wave
                Path { p in
                    p.move(to: CGPoint(x: -20, y: h * 0.35))
                    p.addQuadCurve(
                        to: CGPoint(x: w + 20, y: h * 0.12),
                        control: CGPoint(x: w * 0.48, y: h * 0.02)
                    )
                    p.addLine(to: CGPoint(x: w + 20, y: h * 0.52))
                    p.addQuadCurve(
                        to: CGPoint(x: -20, y: h * 0.72),
                        control: CGPoint(x: w * 0.52, y: h * 0.38)
                    )
                    p.closeSubpath()
                }
                .fill(Color.white.opacity(0.10))

                // Lower deep cobalt curve
                Path { p in
                    p.move(to: CGPoint(x: w * 0.25, y: h))
                    p.addQuadCurve(
                        to: CGPoint(x: w + 20, y: h * 0.48),
                        control: CGPoint(x: w * 0.68, y: h * 0.62)
                    )
                    p.addLine(to: CGPoint(x: w + 20, y: h + 10))
                    p.closeSubpath()
                }
                .fill(ATTTheme.attNavy.opacity(0.28))
            }
        }
    }
}

/// Sleek multi-layer vector smartphone illustration so device cards look realistic and sharp.
struct ATTDeviceIllustration: View {
    enum Style {
        case proTitanium
        case ultramarine
        case fiberGateway
    }

    let style: Style
    var height: CGFloat = 86

    var body: some View {
        switch style {
        case .proTitanium:
            phoneRender(
                frameGradient: [Color(hex: 0x3A3F47), Color(hex: 0x1E2228)],
                screenGradient: [Color(hex: 0x0D1B3E), Color(hex: 0x0066B3), Color(hex: 0x009FDB)],
                accentOrb: Color(hex: 0x7CE0FF),
                tripleCamera: true
            )
        case .ultramarine:
            phoneRender(
                frameGradient: [Color(hex: 0x3B5998), Color(hex: 0x1D3566)],
                screenGradient: [Color(hex: 0x162447), Color(hex: 0x1F4068), Color(hex: 0x009FDB)],
                accentOrb: Color(hex: 0x90CAF9),
                tripleCamera: false
            )
        case .fiberGateway:
            gatewayRender()
        }
    }

    private func phoneRender(
        frameGradient: [Color],
        screenGradient: [Color],
        accentOrb: Color,
        tripleCamera: Bool
    ) -> some View {
        let phoneW = height * 0.50
        let backOffset = height * 0.22

        return ZStack(alignment: .bottomLeading) {
            // Rear phone body (slightly offset to the left, showing camera island)
            RoundedRectangle(cornerRadius: height * 0.11, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: frameGradient,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: phoneW * 0.92, height: height * 0.94)
                .overlay(alignment: .topLeading) {
                    // Camera module
                    RoundedRectangle(cornerRadius: height * 0.05, style: .continuous)
                        .fill(Color.black.opacity(0.32))
                        .frame(width: phoneW * 0.46, height: phoneW * 0.46)
                        .overlay {
                            if tripleCamera {
                                VStack(spacing: 2) {
                                    HStack(spacing: 2) {
                                        lensCircle(size: phoneW * 0.16)
                                        Spacer(minLength: 0)
                                    }
                                    HStack(spacing: 2) {
                                        Spacer(minLength: 0)
                                        lensCircle(size: phoneW * 0.16)
                                    }
                                    HStack(spacing: 2) {
                                        lensCircle(size: phoneW * 0.16)
                                        Spacer(minLength: 0)
                                    }
                                }
                                .padding(3)
                            } else {
                                VStack(spacing: 3) {
                                    lensCircle(size: phoneW * 0.17)
                                    lensCircle(size: phoneW * 0.17)
                                }
                            }
                        }
                        .padding(4)
                }
                .shadow(color: .black.opacity(0.16), radius: 4, x: -1, y: 2)

            // Front screen phone (overlapping to the right)
            RoundedRectangle(cornerRadius: height * 0.11, style: .continuous)
                .fill(Color(hex: 0x111418))
                .frame(width: phoneW, height: height)
                .overlay {
                    RoundedRectangle(cornerRadius: height * 0.09, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: screenGradient,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .overlay {
                            // Subtle wallpaper orb & gloss
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [accentOrb.opacity(0.85), accentOrb.opacity(0.0)],
                                        center: .center,
                                        startRadius: 1,
                                        endRadius: phoneW * 0.55
                                    )
                                )
                                .offset(x: phoneW * 0.12, y: -height * 0.06)
                        }
                        .overlay(alignment: .top) {
                            // Dynamic Island
                            Capsule()
                                .fill(Color.black)
                                .frame(width: phoneW * 0.34, height: height * 0.055)
                                .padding(.top, height * 0.05)
                        }
                        .padding(2.5)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: height * 0.11, style: .continuous)
                        .stroke(Color.white.opacity(0.28), lineWidth: 0.75)
                )
                .offset(x: backOffset)
                .shadow(color: .black.opacity(0.18), radius: 5, x: 1, y: 3)
        }
        .frame(width: phoneW + backOffset + 4, height: height, alignment: .leading)
    }

    private func lensCircle(size: CGFloat) -> some View {
        Circle()
            .fill(Color(hex: 0x0B1320))
            .frame(width: size, height: size)
            .overlay(Circle().stroke(Color.white.opacity(0.35), lineWidth: 0.75))
    }

    private func gatewayRender() -> some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [Color.white, Color(hex: 0xE6ECF2)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .frame(width: height * 0.72, height: height * 0.88)
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color(hex: 0xCBD5E1), lineWidth: 1)
            )
            .overlay(alignment: .bottom) {
                Capsule()
                    .fill(ATTTheme.attBlue)
                    .frame(width: height * 0.28, height: 4)
                    .padding(.bottom, 10)
            }
            .overlay(alignment: .top) {
                ATTGlobeIcon(size: height * 0.22, color: ATTTheme.attBlue)
                    .padding(.top, 12)
            }
            .shadow(color: .black.opacity(0.10), radius: 6, x: 0, y: 3)
    }
}
