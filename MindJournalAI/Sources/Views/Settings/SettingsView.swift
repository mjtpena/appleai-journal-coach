import SwiftUI

struct SettingsView: View {
    @AppStorage("userName") private var name = ""
    @State private var apiKey = KeychainService.shared.load(forKey: "openAIKey") ?? ""
    @EnvironmentObject private var sub: SubscriptionService

    var body: some View {
        NavigationStack {
            Form {
                Section("Profile") {
                    HStack {
                        Text("Name")
                        Spacer()
                        TextField("Name", text: $name)
                            .multilineTextAlignment(.trailing)
                            .accessibilityLabel("Your name")
                    }
                }

                Section {
                    SecureField("OpenAI API Key", text: $apiKey)
                        .accessibilityLabel("OpenAI API Key")
                        .onChange(of: apiKey) { _, new in
                            if new.isEmpty {
                                KeychainService.shared.delete(forKey: "openAIKey")
                            } else {
                                KeychainService.shared.save(new, forKey: "openAIKey")
                            }
                        }
                    Text("Required for Mia's AI responses. Get yours at platform.openai.com")
                        .font(.caption).foregroundStyle(.secondary)
                } header: {
                    Text("API")
                } footer: {
                    Label("Stored securely in the device Keychain", systemImage: "lock.fill")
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

                Section("Privacy") {
                    HStack(spacing: 12) {
                        Image(systemName: "lock.shield.fill")
                            .foregroundStyle(Color(hex: "FF6B6B"))
                            .font(.title2)
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Your data stays on device").font(.subheadline.bold())
                            Text("Journal entries are stored locally and synced privately via iCloud.")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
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
