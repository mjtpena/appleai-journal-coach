import XCTest
import CoreData
@testable import MindJournalAI

@MainActor
final class JournalEntryViewModelTests: XCTestCase {
    var ctx: NSManagedObjectContext!

    override func setUp() {
        ctx = PersistenceController(inMemory: true).container.viewContext
    }

    func testShortContentCannotSubmit() {
        let vm = JournalEntryViewModel(context: ctx)
        vm.content = "short"
        XCTAssertFalse(vm.canSubmit)
    }

    func testLongContentCanSubmit() {
        let vm = JournalEntryViewModel(context: ctx)
        vm.content = String(repeating: "a", count: 15)
        XCTAssertTrue(vm.canSubmit)
    }
}
