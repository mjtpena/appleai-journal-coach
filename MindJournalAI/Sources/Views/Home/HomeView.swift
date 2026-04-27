import SwiftUI
import CoreData

struct HomeView: View {
    @Environment(\.managedObjectContext) private var ctx
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \JournalEntry.date, ascending: false)],
        animation: .default
    )
    private var entries: FetchedResults<JournalEntry>
    @AppStorage("userName") private var name = "Friend"
    @State private var showNewEntry = false

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good morning" }
        else if hour < 17 { return "Good afternoon" }
        else { return "Good evening" }
    }

    /// Counts consecutive distinct calendar days ending today.
    private var streak: Int {
        let cal = Calendar.current
        var distinctDays = Set<Date>()
        for entry in entries {
            if let d = entry.date { distinctDays.insert(cal.startOfDay(for: d)) }
        }
        var count = 0
        var day = cal.startOfDay(for: Date())
        while distinctDays.contains(day) {
            count += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: day) else { break }
            day = prev
        }
        return count
    }

    private var todayPrompts: [String] {
        [
            "What's one thing that surprised you today?",
            "Describe a moment when you felt truly present.",
            "What are you grateful for right now?",
            "What would make tomorrow even better?",
            "What emotion is asking for your attention today?"
        ]
    }
    private var todayPrompt: String {
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
        return todayPrompts[dayOfYear % todayPrompts.count]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    HStack(alignment: .top) {
                        VStack(alignment: .leading) {
                            Text("\(greeting), \(name) 🌱")
                                .font(.title2.bold())
                                .accessibilityAddTraits(.isHeader)
                            Text(Date(), style: .date)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        // Streak counter
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        } label: {
                            VStack(spacing: 2) {
                                Text(streak > 0 ? "🔥" : "🌱")
                                    .font(.system(size: 36))
                                Text(streak == 1 ? "1 day" : "\(streak) days")
                                    .font(.caption2.bold())
                                    .foregroundStyle(streak > 0 ? Color(hex: "FF6B6B") : .secondary)
                                Text("streak")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            .accessibilityLabel("\(streak) day journaling streak")
                        }
                        .buttonStyle(.plain)
                    }

                    // Today's prompt card
                    NavigationLink(destination: NewEntryView()) {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Today's Prompt", systemImage: "sparkles")
                                .font(.caption.bold())
                                .foregroundStyle(Color(hex: "FF6B6B"))
                            Text(todayPrompt).font(.headline)
                            Text("Tap to write your entry →")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color(hex: "FFF8F0"))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(hex: "FFD4B2"), lineWidth: 1))
                    }
                    .foregroundStyle(.primary)
                    .accessibilityLabel("Today's prompt: \(todayPrompt). Tap to write your entry.")

                    // Recent entries or empty state
                    if entries.isEmpty {
                        ContentUnavailableView {
                            Label("Start Your Journey", systemImage: "book.pages")
                        } description: {
                            Text("Write your first entry. Mia is ready to listen.")
                        } actions: {
                            NavigationLink(destination: NewEntryView()) {
                                Text("New Entry")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 24)
                                    .padding(.vertical, 12)
                                    .background(Color(hex: "FF6B6B"))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                        .padding(.top, 20)
                    } else {
                        Text("Recent Entries").font(.headline)
                        ForEach(entries.prefix(3)) { e in
                            NavigationLink(destination: EntryDetailView(entry: e)) {
                                EntryRowView(entry: e)
                                    .background(Color(hex: "FFF8F0"))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            .foregroundStyle(.primary)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("MindJournal AI")
        }
    }
}

