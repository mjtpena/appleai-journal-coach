import SwiftUI

enum MoodScore: Int, CaseIterable {
    case veryBad = 1, bad = 2, neutral = 3, good = 4, great = 5

    var emoji: String {
        switch self {
        case .veryBad: return "😔"
        case .bad: return "😟"
        case .neutral: return "😐"
        case .good: return "🙂"
        case .great: return "😊"
        }
    }

    var label: String {
        switch self {
        case .veryBad: return "Very Bad"
        case .bad: return "Bad"
        case .neutral: return "Neutral"
        case .good: return "Good"
        case .great: return "Great"
        }
    }

    var color: Color {
        switch self {
        case .veryBad: return .red
        case .bad: return .orange
        case .neutral: return .yellow
        case .good: return .mint
        case .great: return .green
        }
    }
}

enum SubscriptionTier: String {
    case free, monthly, annual

    var isPro: Bool { self != .free }
}
