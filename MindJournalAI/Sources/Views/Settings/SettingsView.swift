import SwiftUI

struct SettingsView: View {
    @AppStorage("userName") private var name = ""
    @AppStorage("openAIKey") private var apiKey = ""
    @EnvironmentObject private var sub: SubscriptionService

    var body: some View {
        NavigationStack {
            Form {
                Section("Profile") {
                    HStack {
                        Text("Name")
                        Spacer()
                        TextField("Name", text: $name).multilineTextAlignment(.trailing)
                    }
                }

                Section("API") {
                    SecureField("OpenAI API Key", text: $apiKey)
                    Text("Required for AI responses. Get yours at platform.openai.com")
                        .font(.caption).foregroundStyle(.secondary)
                }

                Section("Subscription") {
                    HStack {
                        Text("Plan")
                        Spacer()
                        Text(sub.tier.rawValue.capitalized).foregroundStyle(Color(hex: "FF6B6B"))
                    }
                    Button("Restore Purchases") {
                        Task { try? await sub.restore() }
                    }
                    .foregroundStyle(Color(hex: "FF6B6B"))
                }

                Section("Legal") {
                    Link("Privacy Policy", destination: URL(string: "https://appleai.app/privacy")!)
                    Link("Terms of Service", destination: URL(string: "https://appleai.app/terms")!)
                }
            }
            .navigationTitle("Settings")
        }
    }
}
