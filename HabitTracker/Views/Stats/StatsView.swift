//
//  StatsView.swift
//  HabitTracker
//
//  Cross-habit analytics dashboard: headline numbers, a 30-day completion
//  trend, the combined weekly pattern, and a per-habit streak leaderboard —
//  all rendered with Swift Charts.
//

import Charts
import CoreData
import SwiftUI

struct StatsView: View {
    @Environment(\.managedObjectContext) private var context

    @FetchRequest(
        sortDescriptors: [SortDescriptor(\Habit.order, order: .forward)],
        animation: .default
    )
    private var habits: FetchedResults<Habit>

    private let trendDays = 30

    var body: some View {
        NavigationStack {
            Group {
                if habits.isEmpty {
                    EmptyStateView(
                        systemImage: "chart.bar.xaxis",
                        title: "No data yet",
                        message: "Once you start tracking habits, your streaks and patterns will appear here."
                    )
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            summaryGrid
                            trendCard
                            weekdayCard
                            leaderboardCard
                        }
                        .padding()
                    }
                    .background(Color(.systemGroupedBackground))
                }
            }
            .navigationTitle("Stats")
        }
    }

    // MARK: - Derived metrics

    private var allHabits: [Habit] { Array(habits) }

    private var bestCurrentStreak: Int {
        allHabits.map(\.currentStreak).max() ?? 0
    }

    private var averageCompletion: Double {
        guard !allHabits.isEmpty else { return 0 }
        let total = allHabits.reduce(0.0) { $0 + $1.completionRate(lastDays: trendDays) }
        return total / Double(allHabits.count)
    }

    private var completedToday: Int {
        allHabits.filter(\.isCompletedToday).count
    }

    /// Per-day completed/total across every habit for the trend chart.
    private var dailyTotals: [DailyTotal] {
        let today = Date().startOfDay
        return (0..<trendDays).reversed().map { offset in
            let date = today.adding(days: -offset)
            // A habit only counts toward "total" once it has been created.
            let active = allHabits.filter { $0.wrappedCreatedAt.startOfDay <= date }
            let completed = active.filter { $0.isCompleted(on: date) }.count
            return DailyTotal(date: date, completed: completed, total: active.count)
        }
    }

    /// Combined weekday completion counts across all habits.
    private var weekdayTotals: [WeekdayStat] {
        var counts: [Int: Int] = [:]
        for habit in allHabits {
            for day in habit.completedDays {
                counts[day.weekdayIndex, default: 0] += 1
            }
        }
        return Weekday.ordered.map {
            WeekdayStat(weekday: $0, count: counts[$0.rawValue] ?? 0)
        }
    }

    // MARK: - Sections

    private var summaryGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
            SummaryTile(
                title: "Today",
                value: "\(completedToday)/\(allHabits.count)",
                systemImage: "checkmark.circle.fill",
                tint: .green
            )
            SummaryTile(
                title: "Best Streak",
                value: "\(bestCurrentStreak)",
                systemImage: "flame.fill",
                tint: .orange
            )
            SummaryTile(
                title: "30-Day Avg",
                value: "\(Int(averageCompletion * 100))%",
                systemImage: "chart.line.uptrend.xyaxis",
                tint: .blue
            )
            SummaryTile(
                title: "Habits",
                value: "\(allHabits.count)",
                systemImage: "square.stack.3d.up.fill",
                tint: .purple
            )
        }
    }

    private var trendCard: some View {
        DetailCard(title: "Completion Rate · Last 30 Days") {
            Chart(dailyTotals) { day in
                AreaMark(
                    x: .value("Date", day.date),
                    y: .value("Rate", day.rate)
                )
                .foregroundStyle(
                    .linearGradient(
                        colors: [Color(hex: HabitPalette.default).opacity(0.4), .clear],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .interpolationMethod(.catmullRom)

                LineMark(
                    x: .value("Date", day.date),
                    y: .value("Rate", day.rate)
                )
                .foregroundStyle(Color(hex: HabitPalette.default))
                .interpolationMethod(.catmullRom)
            }
            .chartYScale(domain: 0...1)
            .chartYAxis {
                AxisMarks(values: [0, 0.5, 1]) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let rate = value.as(Double.self) {
                            Text("\(Int(rate * 100))%")
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: 7)) { value in
                    AxisGridLine()
                    AxisValueLabel(format: .dateTime.month().day())
                }
            }
            .frame(height: 200)
        }
    }

    private var weekdayCard: some View {
        DetailCard(title: "Weekly Pattern") {
            Chart(weekdayTotals) { stat in
                BarMark(
                    x: .value("Day", stat.label),
                    y: .value("Completions", stat.count)
                )
                .foregroundStyle(Color(hex: HabitPalette.default).gradient)
                .cornerRadius(6)
            }
            .frame(height: 180)
        }
    }

    private var leaderboardCard: some View {
        DetailCard(title: "Current Streaks") {
            Chart(allHabits) { habit in
                BarMark(
                    x: .value("Streak", habit.currentStreak),
                    y: .value("Habit", habit.wrappedName)
                )
                .foregroundStyle(habit.color.gradient)
                .cornerRadius(6)
                .annotation(position: .trailing) {
                    Text("\(habit.currentStreak)")
                        .font(.caption2.bold())
                        .foregroundStyle(.secondary)
                }
            }
            .chartXAxis(.hidden)
            .frame(height: CGFloat(allHabits.count * 44 + 20))
        }
    }
}

private struct SummaryTile: View {
    let title: String
    let value: String
    let systemImage: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: systemImage)
                    .foregroundStyle(tint)
                Spacer()
            }
            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .contentTransition(.numericText())
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }
}

#Preview {
    StatsView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
        .environmentObject(NotificationManager.shared)
}
