import SwiftUI
import RevenueCat

@main
struct MindJournalAIApp: App {
    @StateObject private var subscriptionService = SubscriptionService.shared
    let persistence = PersistenceController.shared

    init() {
        Purchases.configure(withAPIKey: "appl_placeholder_revenuecat_key")
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.managedObjectContext, persistence.container.viewContext)
                .environmentObject(subscriptionService)
        }
    }
}
