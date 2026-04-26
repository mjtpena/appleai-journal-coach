import SwiftUI
import RevenueCat

struct PaywallView: View {
    @EnvironmentObject private var sub: SubscriptionService
    @Environment(\.dismiss) private var dismiss
    @State private var selectedPkg: Package?

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("✨ Unlock Full Coaching").font(.title.bold()).padding(.top, 40)

                VStack(alignment: .leading, spacing: 12) {
                    FeatureRow("Unlimited journal entries")
                    FeatureRow("AI coach responds to every entry")
                    FeatureRow("Weekly mood insights & trends")
                    FeatureRow("Monthly personalized report")
                    FeatureRow("Chat coaching anytime")
                }
                .padding().background(Color.gray.opacity(0.08)).cornerRadius(16)

                if let off = sub.offerings?.current {
                    ForEach(off.availablePackages, id: \.identifier) { pkg in
                        Button {
                            selectedPkg = pkg
                        } label: {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(pkg.storeProduct.localizedTitle).font(.headline)
                                    Text(pkg.storeProduct.localizedPriceString).font(.subheadline).foregroundStyle(.secondary)
                                }
                                Spacer()
                                if selectedPkg?.identifier == pkg.identifier {
                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(Color(hex: "FF6B6B"))
                                }
                            }
                            .padding()
                            .background(selectedPkg?.identifier == pkg.identifier ? Color(hex: "FF6B6B").opacity(0.1) : Color.gray.opacity(0.08))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(selectedPkg?.identifier == pkg.identifier ? Color(hex: "FF6B6B") : Color.clear, lineWidth: 1.5)
                            )
                        }
                        .foregroundStyle(.primary)
                    }
                } else {
                    ProgressView()
                }

                Button("Start Free Trial") {
                    guard let p = selectedPkg else { return }
                    Task { try? await sub.purchase(package: p); dismiss() }
                }
                .buttonStyle(CoralButtonStyle()).disabled(selectedPkg == nil)

                Button("Maybe later") { dismiss() }
                    .foregroundStyle(.secondary).font(.subheadline)
                    .padding(.bottom, 24)
            }
            .padding()
        }
        .task { await sub.loadOfferings() }
    }
}

private struct FeatureRow: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        HStack {
            Image(systemName: "checkmark").foregroundStyle(Color(hex: "FF6B6B"))
            Text(text)
            Spacer()
        }
    }
}
