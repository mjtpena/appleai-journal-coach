import Foundation
import CoreData
import UIKit

@MainActor
class JournalEntryViewModel: ObservableObject {
    @Published var content = ""
    @Published var moodScore: MoodScore = .neutral
    @Published var aiResponse: String?
    @Published var isLoading = false
    @Published var error: String?

    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) { self.context = context }

    var canSubmit: Bool { content.count >= 10 }

    func submitEntry() async {
        guard canSubmit else { return }
        isLoading = true
        defer { isLoading = false }
        let apiKey = KeychainService.shared.load(forKey: "openAIKey") ?? ""
        let name = UserDefaults.standard.string(forKey: "userName") ?? "Friend"
        do {
            let response = try await AICoachService.shared.respond(
                to: content,
                mood: moodScore.rawValue,
                userName: name,
                apiKey: apiKey
            )
            aiResponse = response
            try saveEntry(response: response)
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } catch {
            self.error = "Mia couldn't respond right now. Please check your connection and API key."
        }
    }

    private func saveEntry(response: String) throws {
        let entry = JournalEntry(context: context)
        entry.id = UUID()
        entry.date = Date()
        entry.content = content
        entry.moodScore = Int16(moodScore.rawValue)
        entry.aiResponse = response
        try context.save()
    }
}
