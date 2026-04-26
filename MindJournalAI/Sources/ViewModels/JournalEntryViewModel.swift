import Foundation
import CoreData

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
        let apiKey = UserDefaults.standard.string(forKey: "openAIKey") ?? ""
        let name = UserDefaults.standard.string(forKey: "userName") ?? "Friend"
        do {
            let response = try await AICoachService.shared.respond(
                to: content,
                mood: moodScore.rawValue,
                userName: name,
                apiKey: apiKey
            )
            aiResponse = response
            saveEntry(response: response)
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func saveEntry(response: String) {
        let entry = JournalEntry(context: context)
        entry.id = UUID()
        entry.date = Date()
        entry.content = content
        entry.moodScore = Int16(moodScore.rawValue)
        entry.aiResponse = response
        try? context.save()
    }
}
