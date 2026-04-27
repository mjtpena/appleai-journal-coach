import SwiftUI
import CoreData

struct HistoryView: View {
    @Environment(\.managedObjectContext) private var ctx
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \JournalEntry.date, ascending: false)],
        animation: .default
    )
    private var entries: FetchedResults<JournalEntry>
    @State private var search = ""
    @State private var showNewEntry = false

    var filtered: [JournalEntry] {
        search.isEmpty ? Array(entries) : entries.filter { ($0.content ?? "").localizedCaseInsensitiveContains(search) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if entries.isEmpty {
                    ContentUnavailableView {
                        Label("Start Your Journey", systemImage: "book.pages")
                    } description: {
                        Text("Write your first entry. Mia is ready to listen.")
                    } actions: {
                        Button("New Entry") { showNewEntry = true }
                            .buttonStyle(.borderedProminent)
                            .tint(Color(hex: "FF6B6B"))
                    }
                } else if filtered.isEmpty {
                    ContentUnavailableView.search(text: search)
                } else {
                    List(filtered) { e in
                        NavigationLink(destination: EntryDetailView(entry: e)) {
                            EntryRowView(entry: e)
                        }
                    }
                    .searchable(text: $search, prompt: "Search entries")
                }
            }
            .navigationTitle("Journal History")
            .sheet(isPresented: $showNewEntry) { NewEntryView() }
        }
    }
}

struct EntryRowView: View {
    let entry: JournalEntry
    var body: some View {
        HStack(spacing: 12) {
            Text(MoodScore(rawValue: Int(entry.moodScore))?.emoji ?? "😐")
                .font(.title2)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.date ?? Date(), style: .date)
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                Text(entry.content ?? "")
                    .font(.subheadline)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "\(MoodScore(rawValue: Int(entry.moodScore))?.label ?? "Unknown mood"), " +
            "\(entry.date.map { DateFormatter.localizedString(from: $0, dateStyle: .medium, timeStyle: .none) } ?? ""), " +
            (entry.content?.prefix(60).description ?? "")
        )
    }
}

struct EntryDetailView: View {
    let entry: JournalEntry
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Text(entry.date ?? Date(), style: .date)
                        .foregroundStyle(.secondary)
                    Spacer()
                    VStack(spacing: 2) {
                        Text(MoodScore(rawValue: Int(entry.moodScore))?.emoji ?? "😐")
                            .font(.title)
                        Text(MoodScore(rawValue: Int(entry.moodScore))?.label ?? "")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Mood: \(MoodScore(rawValue: Int(entry.moodScore))?.label ?? "Unknown")")
                }
                Text(entry.content ?? "")
                    .font(.system(.body, design: .serif))
                    .lineSpacing(6)
                if let r = entry.aiResponse {
                    Divider()
                    Label("Mia's Response", systemImage: "sparkles")
                        .font(.caption.bold())
                        .foregroundStyle(Color(hex: "FF6B6B"))
                    Text(r)
                        .font(.body)
                        .padding()
                        .background(Color(hex: "FFF8F0"))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding()
        }
        .navigationTitle("Entry")
        .navigationBarTitleDisplayMode(.inline)
    }
}
