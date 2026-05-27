//
//  SampleData.swift
//  HabitTracker
//
//  Seeds an in-memory store so SwiftUI previews show realistic streaks and
//  charts without touching the on-disk database.
//

import CoreData

enum SampleData {
    /// (name, icon, colour, completion pattern over the last 30 days)
    private static let blueprint: [(String, String, String, [Int])] = [
        ("Drink Water", "drop.fill", "0984E3",
         Array(0...20)),                                   // long current streak
        ("Morning Run", "figure.run", "00B894",
         [0, 1, 2, 4, 5, 6, 8, 9, 11, 13, 14, 16, 18, 20, 22]),
        ("Read 20 min", "book.fill", "6C5CE7",
         [1, 2, 3, 5, 7, 8, 10, 12, 15, 18, 21, 24, 27]),
        ("Meditate", "figure.mind.and.body", "00CEC9",
         [0, 3, 6, 9, 12, 15, 18, 21, 24]),
        ("No Sugar", "fork.knife", "E17055",
         [2, 3, 4, 5, 9, 10, 11, 16, 17, 23, 24, 25, 26])
    ]

    @MainActor
    static func seed(into context: NSManagedObjectContext) {
        let today = Date().startOfDay

        for (index, item) in blueprint.enumerated() {
            let habit = Habit(context: context)
            habit.id = UUID()
            habit.name = item.0
            habit.iconName = item.1
            habit.colorHex = item.2
            habit.order = Int16(index)
            habit.createdAt = today.adding(days: -45)
            habit.reminderEnabled = index.isMultiple(of: 2)
            habit.reminderTime = today.addingTimeInterval(8 * 3600)

            for offset in item.3 {
                let completion = HabitCompletion(context: context)
                completion.id = UUID()
                completion.date = today.adding(days: -offset)
                completion.habit = habit
            }
        }

        try? context.save()
    }
}
