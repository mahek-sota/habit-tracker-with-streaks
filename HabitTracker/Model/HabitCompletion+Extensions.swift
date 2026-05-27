//
//  HabitCompletion+Extensions.swift
//  HabitTracker
//
//  A completion is a single day a habit was marked done. We always store the
//  date normalised to midnight so day comparisons are exact.
//

import CoreData

extension HabitCompletion: Identifiable {}

extension HabitCompletion {
    var wrappedDate: Date {
        date ?? Date()
    }
}
