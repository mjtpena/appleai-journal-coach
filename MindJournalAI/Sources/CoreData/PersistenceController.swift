import CoreData

struct PersistenceController {
    static let shared: PersistenceController = {
        let isTest = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
            || CommandLine.arguments.contains("--uitesting")
        return PersistenceController(inMemory: isTest)
    }()

    let container: NSPersistentCloudKitContainer

    init(inMemory: Bool = false) {
        container = NSPersistentCloudKitContainer(name: "MindJournalAI")
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        } else {
            #if !targetEnvironment(simulator)
            if let desc = container.persistentStoreDescriptions.first {
                desc.cloudKitContainerOptions = NSPersistentCloudKitContainerOptions(containerIdentifier: "iCloud.com.appleai.mindjournal")
                desc.setOption(true as NSNumber, forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey)
            }
            #endif
        }
        container.loadPersistentStores { _, error in
            if let error {
                // CloudKit entitlements unavailable in simulator/tests — log and continue
                print("Core Data store warning: \(error.localizedDescription)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
    }

    static var preview: PersistenceController = {
        let c = PersistenceController(inMemory: true)
        let ctx = c.container.viewContext
        let e = JournalEntry(context: ctx)
        e.id = UUID(); e.date = Date(); e.content = "Today was a good day. I felt grateful."; e.moodScore = 4
        e.aiResponse = "It sounds like you experienced a genuinely positive day. Gratitude is a powerful anchor for wellbeing."
        try? ctx.save()
        return c
    }()
}