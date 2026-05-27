//
//  PersistenceController.swift
//  HabitTracker
//
//  The Core Data stack. Offline-first: everything lives in a local SQLite
//  store, so the app is fully functional without a network connection.
//

import CoreData

struct PersistenceController {
    /// Shared on-disk store used by the running app.
    static let shared = PersistenceController()

    /// In-memory store seeded with sample data, used by SwiftUI previews.
    @MainActor
    static let preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        let context = controller.container.viewContext
        SampleData.seed(into: context)
        return controller
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "HabitTracker")

        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }

        // Merge background changes automatically and prefer in-memory edits.
        let description = container.persistentStoreDescriptions.first
        description?.shouldMigrateStoreAutomatically = true
        description?.shouldInferMappingModelAutomatically = true

        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                // In a shipping app you'd surface this gracefully; for a local
                // store the only realistic failures are disk-full / permissions.
                assertionFailure("Unresolved Core Data error \(error), \(error.userInfo)")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    /// Saves the view context if it has pending changes.
    func save() {
        let context = container.viewContext
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            let nsError = error as NSError
            assertionFailure("Failed to save context: \(nsError), \(nsError.userInfo)")
        }
    }
}
