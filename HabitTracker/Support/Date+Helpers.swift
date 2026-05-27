//
//  Date+Helpers.swift
//  HabitTracker
//
//  Calendar math used throughout streak and analytics calculations.
//  All completion logic is day-granular, so we normalise to `startOfDay`.
//

import Foundation

extension Calendar {
    /// A calendar that uses the user's locale but is safe to reuse across the app.
    static let app: Calendar = {
        let calendar = Calendar.current
        return calendar
    }()
}

extension Date {
    /// Midnight at the start of this date in the current calendar.
    var startOfDay: Date {
        Calendar.app.startOfDay(for: self)
    }

    /// The day this date falls on, offset by `days` (can be negative).
    func adding(days: Int) -> Date {
        Calendar.app.date(byAdding: .day, value: days, to: self) ?? self
    }

    /// Whole-day distance from `other` (today - yesterday == 1).
    func days(from other: Date) -> Int {
        let from = other.startOfDay
        let to = startOfDay
        return Calendar.app.dateComponents([.day], from: from, to: to).day ?? 0
    }

    var isToday: Bool { Calendar.app.isDateInToday(self) }

    /// 1 = Sunday ... 7 = Saturday (matches `Calendar.weekday`).
    var weekdayIndex: Int {
        Calendar.app.component(.weekday, from: self)
    }
}

enum Weekday: Int, CaseIterable, Identifiable {
    case sunday = 1, monday, tuesday, wednesday, thursday, friday, saturday

    var id: Int { rawValue }

    /// Localised single-letter symbol, ordered by the calendar.
    var shortSymbol: String {
        let symbols = Calendar.app.veryShortStandaloneWeekdaySymbols
        return symbols[rawValue - 1]
    }

    var fullSymbol: String {
        let symbols = Calendar.app.standaloneWeekdaySymbols
        return symbols[rawValue - 1]
    }

    /// Weekdays ordered starting from the user's first weekday preference.
    static var ordered: [Weekday] {
        let first = Calendar.app.firstWeekday
        return (0..<7).map { offset in
            let raw = (first - 1 + offset) % 7 + 1
            return Weekday(rawValue: raw)!
        }
    }
}
