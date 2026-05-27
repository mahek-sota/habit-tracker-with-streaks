//
//  CalendarHeatmapView.swift
//  HabitTracker
//
//  A GitHub-style contribution grid: one column per week, one cell per day,
//  filled when the habit was completed that day. Read-only — it's a visual
//  summary of consistency.
//

import SwiftUI

struct CalendarHeatmapView: View {
    let completedDays: Set<Date>
    let color: Color
    var weeks: Int = 16

    private let cell: CGFloat = 16
    private let spacing: CGFloat = 3

    /// Columns of 7 days each, oldest week first, aligned to the user's week.
    private var grid: [[Date]] {
        let today = Date().startOfDay
        let calendar = Calendar.app

        // Start of the current week, then walk back `weeks - 1` weeks.
        let startOfThisWeek = calendar.dateInterval(of: .weekOfYear, for: today)?.start ?? today
        let gridStart = startOfThisWeek.adding(days: -(weeks - 1) * 7)

        return (0..<weeks).map { weekOffset in
            (0..<7).map { dayOffset in
                gridStart.adding(days: weekOffset * 7 + dayOffset)
            }
        }
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: spacing) {
                ForEach(grid, id: \.first) { week in
                    VStack(spacing: spacing) {
                        ForEach(week, id: \.self) { day in
                            cellView(for: day)
                        }
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }

    @ViewBuilder
    private func cellView(for day: Date) -> some View {
        let isFuture = day > Date().startOfDay
        let isDone = completedDays.contains(day)

        RoundedRectangle(cornerRadius: 4, style: .continuous)
            .fill(fill(isDone: isDone, isFuture: isFuture))
            .frame(width: cell, height: cell)
            .overlay(
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .strokeBorder(day.isToday ? color : .clear, lineWidth: 1.5)
            )
            .opacity(isFuture ? 0.25 : 1)
    }

    private func fill(isDone: Bool, isFuture: Bool) -> Color {
        if isFuture { return Color.secondary.opacity(0.08) }
        return isDone ? color : Color.secondary.opacity(0.12)
    }
}

#Preview {
    let today = Date().startOfDay
    let days = Set((0..<60).compactMap { offset -> Date? in
        offset % 3 == 0 ? today.adding(days: -offset) : nil
    })
    return CalendarHeatmapView(completedDays: days, color: .green)
        .padding()
}
