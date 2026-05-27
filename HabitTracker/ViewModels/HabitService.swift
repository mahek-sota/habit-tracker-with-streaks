//
//  HabitService.swift
//  HabitTracker
//
//  All Core Data mutations funnel through here so views stay declarative and
//  the side effects (saving, (re)scheduling notifications) live in one place.
//

import CoreData
import Foundation

struct HabitService {
    let context: NSManagedObjectContext

    // MARK: - Create / update

    /// Creates a new habit and appends it after the existing ones.
    @discardableResult
    func create(
        name: String,
        iconName: String,
        colorHex: String,
        notes: String,
        reminderEnabled: Bool,
        reminderTime: Date?
    ) -> Habit {
        let habit = Habit(context: context)
        habit.id = UUID()
        habit.createdAt = Date()
        habit.order = Int16(nextOrder())
        apply(
            to: habit,
            name: name,
            iconName: iconName,
            colorHex: colorHex,
            notes: notes,
            reminderEnabled: reminderEnabled,
            reminderTime: reminderTime
        )
        save()
        refreshReminder(for: habit)
        return habit
    }

    /// Updates an existing habit in place.
    func update(
        _ habit: Habit,
        name: String,
        iconName: String,
        colorHex: String,
        notes: String,
        reminderEnabled: Bool,
        reminderTime: Date?
    ) {
        apply(
            to: habit,
            name: name,
            iconName: iconName,
            colorHex: colorHex,
            notes: notes,
            reminderEnabled: reminderEnabled,
            reminderTime: reminderTime
        )
        save()
        refreshReminder(for: habit)
    }

    private func apply(
        to habit: Habit,
        name: String,
        iconName: String,
        colorHex: String,
        notes: String,
        reminderEnabled: Bool,
        reminderTime: Date?
    ) {
        habit.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        habit.iconName = iconName
        habit.colorHex = colorHex
        habit.notes = notes
        habit.reminderEnabled = reminderEnabled
        habit.reminderTime = reminderEnabled ? reminderTime : nil
    }

    // MARK: - Completion toggling

    /// Marks/unmarks a habit as done for a given day (defaults to today).
    func toggleCompletion(_ habit: Habit, on date: Date = Date()) {
        let day = date.startOfDay
        if let existing = (habit.completions as? Set<HabitCompletion>)?
            .first(where: { $0.date?.startOfDay == day }) {
            context.delete(existing)
        } else {
            let completion = HabitCompletion(context: context)
            completion.id = UUID()
            completion.date = day
            completion.habit = habit
        }
        save()
    }

    // MARK: - Delete / reorder

    func delete(_ habit: Habit) {
        NotificationManager.shared.cancelReminder(for: habit)
        context.delete(habit)
        save()
    }

    func delete(at offsets: IndexSet, in habits: [Habit]) {
        for index in offsets where habits.indices.contains(index) {
            delete(habits[index])
        }
    }

    func move(from source: IndexSet, to destination: Int, in habits: [Habit]) {
        var reordered = habits
        reordered.move(fromOffsets: source, toOffset: destination)
        for (index, habit) in reordered.enumerated() {
            habit.order = Int16(index)
        }
        save()
    }

    // MARK: - Helpers

    private func nextOrder() -> Int {
        let request = Habit.sortedFetchRequest()
        let habits = (try? context.fetch(request)) ?? []
        return (habits.map { Int($0.order) }.max() ?? -1) + 1
    }

    private func refreshReminder(for habit: Habit) {
        if habit.reminderEnabled, let time = habit.reminderTime {
            NotificationManager.shared.scheduleReminder(for: habit, at: time)
        } else {
            NotificationManager.shared.cancelReminder(for: habit)
        }
    }

    private func save() {
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            assertionFailure("HabitService save failed: \(error)")
        }
    }
}
