//
//  HabitRowView.swift
//  HabitTracker
//
//  A single habit in the Today list: icon, name, current streak, weekly
//  completion ring, and the tap-to-complete button.
//

import SwiftUI

struct HabitRowView: View {
    @ObservedObject var habit: Habit
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            iconBadge

            VStack(alignment: .leading, spacing: 4) {
                Text(habit.wrappedName)
                    .font(.headline)
                    .strikethrough(habit.isCompletedToday, color: .secondary)
                    .foregroundStyle(habit.isCompletedToday ? .secondary : .primary)

                HStack(spacing: 8) {
                    StreakBadge(streak: habit.currentStreak, color: habit.color)
                    if habit.reminderEnabled {
                        Image(systemName: "bell.fill")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Spacer(minLength: 8)

            ProgressRing(
                progress: habit.completionRate(lastDays: 7),
                color: habit.color,
                lineWidth: 4
            )
            .frame(width: 26, height: 26)

            CheckmarkButton(
                isCompleted: habit.isCompletedToday,
                color: habit.color,
                action: onToggle
            )
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
    }

    private var iconBadge: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(habit.color.opacity(0.18))
                .frame(width: 44, height: 44)
            Image(systemName: habit.wrappedIconName)
                .font(.system(size: 20))
                .foregroundStyle(habit.color)
        }
    }
}
