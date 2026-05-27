//
//  TodayView.swift
//  HabitTracker
//
//  The home screen: a daily progress header plus the list of habits to check
//  off. Supports add, edit, delete, reorder, and drill-in to detail.
//

import CoreData
import SwiftUI

struct TodayView: View {
    @Environment(\.managedObjectContext) private var context

    @FetchRequest(
        sortDescriptors: [
            SortDescriptor(\Habit.order, order: .forward),
            SortDescriptor(\Habit.createdAt, order: .forward)
        ],
        animation: .default
    )
    private var habits: FetchedResults<Habit>

    @State private var editingHabit: Habit?
    @State private var showingAdd = false

    private var service: HabitService { HabitService(context: context) }

    private var completedToday: Int {
        habits.filter(\.isCompletedToday).count
    }

    var body: some View {
        NavigationStack {
            Group {
                if habits.isEmpty {
                    EmptyStateView(
                        systemImage: "checklist",
                        title: "No habits yet",
                        message: "Add your first habit and start building a streak today.",
                        actionTitle: "Add Habit",
                        action: { showingAdd = true }
                    )
                } else {
                    habitList
                }
            }
            .navigationTitle("Today")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAdd = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Add habit")
                }
                if !habits.isEmpty {
                    ToolbarItem(placement: .topBarLeading) {
                        EditButton()
                    }
                }
            }
            .sheet(isPresented: $showingAdd) {
                AddEditHabitView()
            }
            .sheet(item: $editingHabit) { habit in
                AddEditHabitView(habit: habit)
            }
        }
    }

    private var habitList: some View {
        List {
            Section {
                DailyProgressHeader(
                    completed: completedToday,
                    total: habits.count
                )
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }

            Section {
                ForEach(habits) { habit in
                    NavigationLink {
                        HabitDetailView(habit: habit)
                    } label: {
                        HabitRowView(habit: habit) {
                            service.toggleCompletion(habit)
                        }
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            service.delete(habit)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                        Button {
                            editingHabit = habit
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                        .tint(.indigo)
                    }
                }
                .onDelete { offsets in
                    service.delete(at: offsets, in: Array(habits))
                }
                .onMove { source, destination in
                    service.move(from: source, to: destination, in: Array(habits))
                }
            }
        }
        .listStyle(.insetGrouped)
    }
}

/// The progress summary card shown at the top of the list.
private struct DailyProgressHeader: View {
    let completed: Int
    let total: Int

    private var fraction: Double {
        total == 0 ? 0 : Double(completed) / Double(total)
    }

    var body: some View {
        HStack(spacing: 18) {
            ProgressRing(
                progress: fraction,
                color: Color(hex: HabitPalette.default),
                lineWidth: 9,
                content: AnyView(
                    Text("\(Int(fraction * 100))%")
                        .font(.headline.bold())
                        .contentTransition(.numericText())
                )
            )
            .frame(width: 64, height: 64)

            VStack(alignment: .leading, spacing: 4) {
                Text(Date.now, format: .dateTime.weekday(.wide).month().day())
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(headline)
                    .font(.title3.bold())
            }
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .padding(.horizontal)
        .padding(.top, 8)
    }

    private var headline: String {
        if total == 0 { return "Let's get started" }
        if completed == total { return "All done! 🎉" }
        return "\(completed) of \(total) done"
    }
}

#Preview {
    TodayView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
        .environmentObject(NotificationManager.shared)
}
