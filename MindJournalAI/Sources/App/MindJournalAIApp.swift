import SwiftUI
import RevenueCat

@main
struct MindJournalAIApp: App {
    @StateObject private var subscriptionService = SubscriptionService.shared
    let persistence = PersistenceController.shared

    init() {
        if let key = Bundle.main.object(forInfoDictionaryKey: "RevenueCatAPIKey") as? String,
           !key.isEmpty, !key.hasPrefix("REPLACE_WITH") {
            Purchases.configure(withAPIKey: key)
        }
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
