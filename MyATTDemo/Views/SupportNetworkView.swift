import SwiftUI

struct SupportNetworkView: View {
    @State private var isRunningDiagnostic = false
    @State private var lastCheckedLabel = "Checked 2m ago"
    @State private var downloadMbps = 412
    @State private var uploadMbps = 48
    @State private var latencyMs = 14
    @State private var showingChatSheet = false

    var body: some View {
        VStack(spacing: 0) {
            topBar

            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    networkHealthCard
                    liveChatCard
                    quickHelpCard
                }
                .padding(.horizontal, ATTTheme.horizontalPadding)
                .padding(.top, 16)
                .padding(.bottom, 28)
            }
        }
        .background(ATTTheme.surfaceBackground)
        .sheet(isPresented: $showingChatSheet) {
            SupportChatSheet()
        }
    }

    private var topBar: some View {
        HStack {
            Text("Support & Network")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(ATTTheme.textPrimary)
            Spacer()
            HStack(spacing: 5) {
                Circle()
                    .fill(ATTTheme.successGreen)
                    .frame(width: 8, height: 8)
                Text("5G+ Live")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(ATTTheme.successGreen)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(ATTTheme.successGreenBg)
            .clipShape(Capsule())
        }
        .padding(.horizontal, ATTTheme.horizontalPadding)
        .padding(.vertical, 12)
        .background(Color.white)
        .overlay(alignment: .bottom) {
            Divider()
        }
    }

    private var networkHealthCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(ATTTheme.attBlue.opacity(0.14))
                        .frame(width: 48, height: 48)
                    Image(systemName: "antenna.radiowaves.left.and.right")
                        .font(.system(size: 21, weight: .semibold))
                        .foregroundColor(ATTTheme.attActionBlue)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("5G+ Ultra Capacity")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(ATTTheme.textPrimary)
                    Text("All systems operational • \(lastCheckedLabel)")
                        .font(.system(size: 13))
                        .foregroundColor(ATTTheme.textSecondary)
                }

                Spacer()
            }

            HStack(spacing: 10) {
                metricTile(label: "Download", value: "\(downloadMbps)", unit: "Mbps")
                metricTile(label: "Upload", value: "\(uploadMbps)", unit: "Mbps")
                metricTile(label: "Latency", value: "\(latencyMs)", unit: "ms")
            }

            Button {
                runDiagnostic()
            } label: {
                HStack(spacing: 8) {
                    if isRunningDiagnostic {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Image(systemName: "speedometer")
                    }
                    Text(isRunningDiagnostic ? "Testing 5G+ connection..." : "Run network health check")
                }
            }
            .buttonStyle(ATTPrimaryButtonStyle(isDisabled: isRunningDiagnostic))
            .disabled(isRunningDiagnostic)
            .accessibilityIdentifier("support_run_diagnostic_button")
        }
        .attCard()
    }

    private func metricTile(label: String, value: String, unit: String) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(ATTTheme.textSecondary)
            Text(value)
                .font(.system(size: 22, weight: .bold))
                .monospacedDigit()
                .foregroundColor(ATTTheme.attDeepNavy)
            Text(unit)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(ATTTheme.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(ATTTheme.innerRowBackground)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private var liveChatCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(ATTTheme.attBlue)
                        .frame(width: 44, height: 44)
                    Image(systemName: "bubble.left.and.bubble.right.fill")
                        .font(.system(size: 18))
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Need help? Chat live")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(ATTTheme.textPrimary)
                    Text("24/7 Virtual Assistant & AT&T Support specialists")
                        .font(.system(size: 13))
                        .foregroundColor(ATTTheme.textSecondary)
                }
            }

            Button {
                showingChatSheet = true
            } label: {
                Text("Chat with us")
            }
            .buttonStyle(ATTOutlinedButtonStyle())
            .accessibilityIdentifier("support_chat_button")
        }
        .attCard()
    }

    private var quickHelpCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("QUICK DIAGNOSTICS & GUIDES")
                .attSectionHeader()

            VStack(spacing: 0) {
                helpRow(icon: "map", title: "Check local outage map", subtitle: "No outages reported in your area")
                Divider().padding(.leading, 46)
                helpRow(icon: "wifi.router", title: "Restart AT&T Fiber Gateway", subtitle: "BGW320-505 • Online (99.98% uptime)")
                Divider().padding(.leading, 46)
                helpRow(icon: "simcard", title: "eSIM & Device Activation", subtitle: "Instant setup for upgraded iPhones")
            }
            .background(ATTTheme.innerRowBackground)
            .clipShape(RoundedRectangle(cornerRadius: ATTTheme.innerRowCornerRadius, style: .continuous))
        }
        .attCard()
    }

    private func helpRow(icon: String, title: String, subtitle: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(ATTTheme.attActionBlue)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(ATTTheme.textPrimary)
                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundColor(ATTTheme.textSecondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(ATTTheme.textSecondary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }

    private func runDiagnostic() {
        isRunningDiagnostic = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            downloadMbps = Int.random(in: 398...446)
            uploadMbps = Int.random(in: 44...56)
            latencyMs = Int.random(in: 11...16)
            lastCheckedLabel = "Checked just now"
            isRunningDiagnostic = false
        }
    }
}

struct SupportChatSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var draft = ""
    @State private var messages: [(sender: String, body: String, isUser: Bool)] = [
        ("Jane", "Hi Jordan! I'm Jane, your AT&T Support specialist. How can I help with your wireless plan, billing, or 5G+ connection today?", false)
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Connected header matching official MyAT&T Chat reference
                VStack(spacing: 8) {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 32, weight: .light))
                        .foregroundColor(ATTTheme.successGreen)
                    Text("Successfully connected to live agent")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(ATTTheme.textPrimary)
                    HStack(spacing: 5) {
                        Image(systemName: "checkmark.circle")
                            .font(.system(size: 12))
                            .foregroundColor(ATTTheme.successGreen)
                        Text("Connected to live agent: Jane")
                            .font(.system(size: 12))
                            .foregroundColor(ATTTheme.textSecondary)
                    }
                }
                .padding(.vertical, 16)
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .overlay(alignment: .bottom) { Divider() }

                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        ForEach(Array(messages.enumerated()), id: \.offset) { _, msg in
                            HStack(alignment: .top, spacing: 10) {
                                if !msg.isUser {
                                    Circle()
                                        .fill(ATTTheme.attBlue)
                                        .frame(width: 32, height: 32)
                                        .overlay(
                                            Image(systemName: "person")
                                                .font(.system(size: 15))
                                                .foregroundColor(.white)
                                        )
                                } else {
                                    Spacer()
                                }

                                VStack(alignment: msg.isUser ? .trailing : .leading, spacing: 4) {
                                    if !msg.isUser {
                                        Text("\(msg.sender) • AT&T's Support specialist")
                                            .font(.system(size: 11, weight: .medium))
                                            .foregroundColor(ATTTheme.textSecondary)
                                    }
                                    Text(msg.body)
                                        .font(.system(size: 14))
                                        .foregroundColor(msg.isUser ? .white : ATTTheme.textPrimary)
                                        .padding(12)
                                        .background(msg.isUser ? ATTTheme.attActionBlue : ATTTheme.innerRowBackground)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }

                                if !msg.isUser { Spacer(minLength: 24) }
                            }
                        }
                    }
                    .padding(16)
                }

                Divider()

                HStack(spacing: 10) {
                    TextField("Type a message...", text: $draft)
                        .textFieldStyle(.roundedBorder)
                    Button("Send") {
                        let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else { return }
                        messages.append(("Jordan", trimmed, true))
                        draft = ""
                        messages.append(("Jane", "Got it! I can confirm your line 555.014.8920 is eligible for the $1,000 trade-in promo and AutoPay discount.", false))
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(ATTTheme.attActionBlue)
                }
                .padding(12)
                .background(Color.white)
            }
            .navigationTitle("Chat with us")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(ATTTheme.textPrimary)
                    }
                }
            }
        }
    }
}
