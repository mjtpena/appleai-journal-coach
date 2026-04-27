import SwiftUI
import Charts
import CoreData

struct InsightsView: View {
    @Environment(\.managedObjectContext) private var ctx
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \JournalEntry.date, ascending: false)],
        animation: .default
    )
    private var entries: FetchedResults<JournalEntry>
    @EnvironmentObject private var sub: SubscriptionService

    struct MoodPoint: Identifiable {
        let id = UUID()
        let date: Date
        let score: Int
    }

    var moodData: [MoodPoint] {
        entries.prefix(30).compactMap { e in
            guard let d = e.date else { return nil }
            return MoodPoint(date: d, score: Int(e.moodScore))
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if entries.isEmpty {
                        ContentUnavailableView(
                            "No entries yet",
                            systemImage: "chart.line.uptrend.xyaxis",
                            description: Text("Start journaling to see your mood trends.")
                        )
                    } else {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Mood Trend (Last 30 days)").font(.headline)
                            Chart(moodData) { point in
                                LineMark(
                                    x: .value("Date", point.date),
                                    y: .value("Mood", point.score)
                                )
                                .interpolationMethod(.catmullRom)
                                .foregroundStyle(Color(hex: "FF6B6B"))

                                AreaMark(
                                    x: .value("Date", point.date),
                                    y: .value("Mood", point.score)
                                )
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color(hex: "FF6B6B").opacity(0.3), Color(hex: "FF6B6B").opacity(0.01)],
                                        startPoint: .top, endPoint: .bottom
                                    )
                                )

                                PointMark(
                                    x: .value("Date", point.date),
                                    y: .value("Mood", point.score)
                                )
                                .foregroundStyle(Color(hex: "FF6B6B"))
                                .symbolSize(40)
                            }
                            .chartYScale(domain: 1...5)
                            .chartYAxis {
                                AxisMarks(values: [1, 2, 3, 4, 5]) { val in
                                    AxisGridLine()
                                    AxisValueLabel {
                                        if let v = val.as(Int.self),
                                           let mood = MoodScore(rawValue: v) {
                                            Text(mood.emoji).font(.caption2)
                                        }
                                    }
                                }
                            }
                            .chartXAxis {
                                AxisMarks(values: .stride(by: .day, count: 7)) { _ in
                                    AxisGridLine()
                                    AxisValueLabel(format: .dateTime.month().day())
                                }
                            }
                            .frame(height: 220)
                            .accessibilityLabel("Mood trend chart for the last 30 days")
                        }
                        .padding()
                        .background(Color.gray.opacity(0.06))
                        .clipShape(RoundedRectangle(cornerRadius: 16))

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Your Stats").font(.headline)
                            HStack {
                                StatCard(label: "Total Entries", value: "\(entries.count)")
                                StatCard(
                                    label: "Avg Mood",
                                    value: entries.isEmpty ? "—" : String(
                                        format: "%.1f",
                                        Double(entries.map { Int($0.moodScore) }.reduce(0, +)) / Double(entries.count)
                                    )
                                )
                                StatCard(
                                    label: "Best Mood",
                                    value: MoodScore(rawValue: entries.map { Int($0.moodScore) }.max() ?? 3)?.emoji ?? "—"
                                )
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Insights")
        }
    }
}

struct StatCard: View {
    let label: String
    let value: String
    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(.title.bold())
            Text(label).font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.gray.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(value)")
    }
}
