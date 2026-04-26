import XCTest
@testable import MindJournalAI

final class MoodModelTests: XCTestCase {
    func testAllMoodScoresHaveEmoji() {
        for mood in MoodScore.allCases {
            XCTAssertFalse(mood.emoji.isEmpty)
        }
    }

    func testMoodRawValues() {
        XCTAssertEqual(MoodScore.veryBad.rawValue, 1)
        XCTAssertEqual(MoodScore.great.rawValue, 5)
    }

    func testSubscriptionTierIsPro() {
        XCTAssertFalse(SubscriptionTier.free.isPro)
        XCTAssertTrue(SubscriptionTier.monthly.isPro)
        XCTAssertTrue(SubscriptionTier.annual.isPro)
    }
}
