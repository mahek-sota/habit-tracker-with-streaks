//
//  HabitDetailView.swift
//  HabitTracker
//
//  Per-habit deep dive: headline stats, a contribution heatmap, and a weekly
//  pattern chart built with Swift Charts.
//

import Charts
import SwiftUI

struct HabitDetailView: View {
    @Environment(\.managedObjectContext) private var context
    @ObservedObject var habit: Habit

    @State private var showingEdit = false

    private var service: HabitService { HabitService(context: context) }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                header
                statsGrid
                toggleButton
                heatmapCard
                weekdayChartCard
                if !habit.wrappedNotes.isEmpty {
                    notesCard
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(habit.wrappedName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit") { showingEdit = true }
            }
        }
        .sheet(isPresented: $showingEdit) {
            AddEditHabitView(habit: habit)
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(habit.color.opacity(0.18))
                    .frame(width: 88, height: 88)
                Image(systemName: habit.wrappedIconName)
                    .font(.system(size: 40))
                    .foregroundStyle(habit.color)
            }
            Text("Started \(habit.wrappedCreatedAt, format: .dateTime.month().day().year())")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Stat cards

    private var statsGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
            StatCard(
                title: "Current Streak",
                value: "\(habit.currentStreak)",
                unit: habit.currentStreak == 1 ? "day" : "days",
                systemImage: "flame.fill",
                tint: .orange
            )
            StatCard(
                title: "Longest Streak",
                value: "\(habit.longestStreak)",
                unit: habit.longestStreak == 1 ? "day" : "days",
                systemImage: "trophy.fill",
                tint: .yellow
            )
            StatCard(
                title: "Completion",
                value: "\(Int(habit.allTimeCompletionRate * 100))%",
                unit: "all time",
                systemImage: "chart.pie.fill",
                tint: habit.color
            )
            StatCard(
                title: "Total Done",
                value: "\(habit.completedDays.count)",
                unit: "times",
                systemImage: "checkmark.seal.fill",
                tint: .green
            )
        }
    }

    private var toggleButton: some View {
        Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                service.toggleCompletion(habit)
            }
            Haptics.success()
        } label: {
            Label(
                habit.isCompletedToday ? "Completed Today" : "Mark as Done Today",
                systemImage: habit.isCompletedToday ? "checkmark.circle.fill" : "circle"
            )
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
        }
        .buttonStyle(.borderedProminent)
        .tint(habit.isCompletedToday ? .green : habit.color)
        .controlSize(.large)
    }

    // MARK: - Heatmap

    private var heatmapCard: some View {
        DetailCard(title: "Last 16 Weeks") {
            CalendarHeatmapView(completedDays: habit.completedDays, color: habit.color)
        }
    }

    // MARK: - Weekly pattern chart

    private var weekdayChartCard: some View {
        DetailCard(title: "Weekly Pattern") {
            Chart(habit.weekdayPattern) { stat in
                BarMark(
                    x: .value("Day", stat.label),
                    y: .value("Completions", stat.count)
                )
                .foregroundStyle(habit.color.gradient)
                .cornerRadius(6)
            }
            .chartYAxis {
                AxisMarks(position: .leading)
            }
            .frame(height: 180)
        }
    }

    private var notesCard: some View {
        DetailCard(title: "Notes") {
            Text(habit.wrappedNotes)
                .font(.body)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - Reusable cards

private struct StatCard: View {
    let title: String
    let value: String
    let unit: String
    let systemImage: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(tint)
            Text(value)
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .contentTransition(.numericText())
            Text("\(title) · \(unit)")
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

struct DetailCard<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
            content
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
    let context = PersistenceController.preview.container.viewContext
    let habit = (try? context.fetch(Habit.sortedFetchRequest()))?.first
    return NavigationStack {
        if let habit {
            HabitDetailView(habit: habit)
                .environment(\.managedObjectContext, context)
                .environmentObject(NotificationManager.shared)
        }
    }
}
