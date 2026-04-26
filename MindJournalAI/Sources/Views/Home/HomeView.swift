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

    private var greeting: String {
        Calendar.current.component(.hour, from: Date()) < 12 ? "Good morning" : "Good evening"
    }

    private var streak: Int {
        var count = 0
        var day = Calendar.current.startOfDay(for: Date())
        for entry in entries {
            let entryDay = Calendar.current.startOfDay(for: entry.date ?? .distantPast)
            if entryDay == day {
                count += 1
                day = Calendar.current.date(byAdding: .day, value: -1, to: day)!
            } else if entryDay < day {
                break
            }
        }
        return count
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("\(greeting), \(name) 🌱").font(.title2.bold())
                            Text(Date(), style: .date).font(.subheadline).foregroundStyle(.secondary)
                        }
                        Spacer()
                        VStack {
                            Text("🔥").font(.title)
                            Text("\(streak) day streak").font(.caption2).foregroundStyle(.secondary)
                        }
                    }

                    NavigationLink(destination: NewEntryView()) {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Today's Prompt", systemImage: "sparkles")
                                .font(.caption).foregroundStyle(Color(hex: "FF6B6B"))
                            Text("What's one thing that surprised you today?").font(.headline)
                            Text("Tap to write your entry →").font(.caption).foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding().background(Color(hex: "FFF8F0")).cornerRadius(16)
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(hex: "FFD4B2"), lineWidth: 1))
                    }
                    .foregroundStyle(.primary)

                    if !entries.isEmpty {
                        Text("Recent Entries").font(.headline)
                        ForEach(entries.prefix(3)) { e in
                            NavigationLink(destination: EntryDetailView(entry: e)) {
                                EntryRowView(entry: e)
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
