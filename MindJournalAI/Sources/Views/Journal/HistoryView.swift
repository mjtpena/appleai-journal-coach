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

    var filtered: [JournalEntry] {
        search.isEmpty ? Array(entries) : entries.filter { ($0.content ?? "").localizedCaseInsensitiveContains(search) }
    }

    var body: some View {
        NavigationStack {
            List(filtered) { e in
                NavigationLink(destination: EntryDetailView(entry: e)) { EntryRowView(entry: e) }
            }
            .searchable(text: $search)
            .navigationTitle("Journal History")
        }
    }
}

struct EntryRowView: View {
    let entry: JournalEntry
    var body: some View {
        HStack(spacing: 12) {
            Text(MoodScore(rawValue: Int(entry.moodScore))?.emoji ?? "😐").font(.title2)
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.date ?? Date(), style: .date).font(.caption.bold()).foregroundStyle(.secondary)
                Text(entry.content ?? "").font(.subheadline).lineLimit(2)
            }
        }
        .padding(.vertical, 4)
    }
}

struct EntryDetailView: View {
    let entry: JournalEntry
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Text(entry.date ?? Date(), style: .date).foregroundStyle(.secondary)
                    Spacer()
                    Text(MoodScore(rawValue: Int(entry.moodScore))?.emoji ?? "😐").font(.title)
                }
                Text(entry.content ?? "").font(.body)
                if let r = entry.aiResponse {
                    Divider()
                    Label("Mia's Response", systemImage: "sparkles")
                        .font(.caption.bold()).foregroundStyle(Color(hex: "FF6B6B"))
                    Text(r).font(.body).padding().background(Color(hex: "FFF8F0")).cornerRadius(12)
                }
            }
            .padding()
        }
        .navigationTitle("Entry")
        .navigationBarTitleDisplayMode(.inline)
    }
}
