import SwiftUI
import RevenueCat

@main
struct MindJournalAIApp: App {
    @StateObject private var subscriptionService = SubscriptionService.shared
    let persistence = PersistenceController.shared

    init() {
        Purchases.configure(withAPIKey: "appl_placeholder_revenuecat_key")
        migrateAPIKeyToKeychain()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.managedObjectContext, persistence.container.viewContext)
                .environmentObject(subscriptionService)
        }
    }

    /// One-time migration: move API key from UserDefaults to Keychain.
    private func migrateAPIKeyToKeychain() {
        let ud = UserDefaults.standard
        if let legacy = ud.string(forKey: "openAIKey"), !legacy.isEmpty {
            KeychainService.shared.save(legacy, forKey: "openAIKey")
            ud.removeObject(forKey: "openAIKey")
        }
    }
}
