import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            HomeView().tabItem { Label("Home", systemImage: "house.fill") }
            NewEntryView().tabItem { Label("Journal", systemImage: "pencil") }
            HistoryView().tabItem { Label("History", systemImage: "calendar") }
            InsightsView().tabItem { Label("Insights", systemImage: "chart.bar.fill") }
            SettingsView().tabItem { Label("Settings", systemImage: "gear") }
        }
        .tint(Color(hex: "FF6B6B"))
    }
}
