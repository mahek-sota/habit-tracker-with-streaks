//
//  HabitStatistics.swift
//  HabitTracker
//
//  Lightweight value types consumed by Swift Charts. Keeping these as plain
//  structs (rather than Core Data objects) keeps the chart code simple and
//  makes them trivially Identifiable.
//

import Foundation

/// One day's completion state for a single habit.
struct DayStat: Identifiable {
    let date: Date
    let completed: Bool
    var id: Date { date }
}

/// Completion count for one weekday across a habit's history.
struct WeekdayStat: Identifiable {
    let weekday: Weekday
    let count: Int
    var id: Int { weekday.rawValue }
    var label: String { weekday.shortSymbol }
}

/// Aggregate completion total for one calendar day across *all* habits.
struct DailyTotal: Identifiable {
    let date: Date
    let completed: Int
    let total: Int
    var id: Date { date }
    var rate: Double { total == 0 ? 0 : Double(completed) / Double(total) }
}
