import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var done = false
    @AppStorage("userName") private var userName = ""
    @State private var step = 0
    @State private var localName = ""
    @State private var showPaywall = false

    let goals = ["Stress relief", "Self-discovery", "Habit building", "Emotional healing"]

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: "FFF8F0"), Color(hex: "FFD4B2")], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            VStack(spacing: 32) {
                switch step {
                case 0:
                    VStack(spacing: 24) {
                        Spacer()
                        Text("🌱").font(.system(size: 80))
                            .accessibilityHidden(true)
                        Text("Hello there")
                            .font(.largeTitle.bold())
                            .accessibilityAddTraits(.isHeader)
                        Text("Let's build a journaling habit together")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                        Spacer()
                        Button("Get Started") { withAnimation { step = 1 } }
                            .buttonStyle(CoralButtonStyle())
                    }
                case 1:
                    VStack(spacing: 20) {
                        Text("What brings you here?")
                            .font(.title.bold())
                            .accessibilityAddTraits(.isHeader)
                        ForEach(goals, id: \.self) { g in
                            Button(g) { withAnimation { step = 2 } }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .foregroundStyle(.primary)
                                .shadow(color: .black.opacity(0.05), radius: 4)
                        }
                    }
                default:
                    VStack(spacing: 24) {
                        Spacer()
                        Text("What should we call you?")
                            .font(.title.bold())
                            .accessibilityAddTraits(.isHeader)
                        TextField("Your name", text: $localName)
                            .font(.title2)
                            .multilineTextAlignment(.center)
                            .padding()
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .accessibilityLabel("Enter your name")
                        Spacer()
                        Button("Continue") {
                            userName = localName
                            done = true
                            showPaywall = true
                            NotificationService.requestPermissionAndSchedule()
                        }
                        .buttonStyle(CoralButtonStyle())
                        .disabled(localName.isEmpty)
                    }
                }
            }
            .padding()
        }
        .sheet(isPresented: $showPaywall) { PaywallView() }
    }
}

struct CoralButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(hex: "FF6B6B"))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.2, dampingFraction: 0.8), value: configuration.isPressed)
    }
}

extension Color {
    init(hex: String) {
        let s = Scanner(string: hex)
        var rgb: UInt64 = 0
        s.scanHexInt64(&rgb)
        self.init(
            red: Double((rgb >> 16) & 0xFF) / 255,
            green: Double((rgb >> 8) & 0xFF) / 255,
            blue: Double(rgb & 0xFF) / 255
        )
    }
}
