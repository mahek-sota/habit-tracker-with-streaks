//
//  AddEditHabitView.swift
//  HabitTracker
//
//  Create or edit a habit: name, icon, colour, optional notes, and a daily
//  reminder. Reused for both flows — pass an existing habit to edit.
//

import SwiftUI

struct AddEditHabitView: View {
    @Environment(\.managedObjectContext) private var context
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var notifications: NotificationManager

    /// nil = creating a new habit.
    var habit: Habit?

    @State private var name: String = ""
    @State private var iconName: String = HabitIcon.default
    @State private var colorHex: String = HabitPalette.default
    @State private var notes: String = ""
    @State private var reminderEnabled = false
    @State private var reminderTime = Calendar.app.date(
        bySettingHour: 9, minute: 0, second: 0, of: Date()
    ) ?? Date()

    private var isEditing: Bool { habit != nil }
    private var selectedColor: Color { Color(hex: colorHex) }
    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private let iconColumns = Array(repeating: GridItem(.flexible()), count: 6)
    private let colorColumns = Array(repeating: GridItem(.flexible()), count: 5)

    var body: some View {
        NavigationStack {
            Form {
                previewSection
                detailsSection
                iconSection
                colorSection
                reminderSection
            }
            .navigationTitle(isEditing ? "Edit Habit" : "New Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(trimmedName.isEmpty)
                }
            }
            .onAppear(perform: loadIfEditing)
        }
    }

    // MARK: - Sections

    private var previewSection: some View {
        Section {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(selectedColor.opacity(0.18))
                        .frame(width: 52, height: 52)
                    Image(systemName: iconName)
                        .font(.system(size: 24))
                        .foregroundStyle(selectedColor)
                }
                Text(trimmedName.isEmpty ? "Your habit" : trimmedName)
                    .font(.title3.bold())
                    .foregroundStyle(trimmedName.isEmpty ? .secondary : .primary)
                Spacer()
            }
            .padding(.vertical, 4)
        }
    }

    private var detailsSection: some View {
        Section("Habit") {
            TextField("Name", text: $name)
                .textInputAutocapitalization(.sentences)
            TextField("Notes (optional)", text: $notes, axis: .vertical)
                .lineLimit(1...3)
        }
    }

    private var iconSection: some View {
        Section("Icon") {
            LazyVGrid(columns: iconColumns, spacing: 12) {
                ForEach(HabitIcon.all, id: \.self) { icon in
                    Image(systemName: icon)
                        .font(.system(size: 20))
                        .frame(width: 40, height: 40)
                        .foregroundStyle(icon == iconName ? .white : selectedColor)
                        .background(
                            Circle().fill(icon == iconName ? selectedColor : selectedColor.opacity(0.12))
                        )
                        .onTapGesture {
                            Haptics.selection()
                            iconName = icon
                        }
                }
            }
            .padding(.vertical, 4)
        }
    }

    private var colorSection: some View {
        Section("Colour") {
            LazyVGrid(columns: colorColumns, spacing: 12) {
                ForEach(HabitPalette.colors, id: \.self) { hex in
                    Circle()
                        .fill(Color(hex: hex))
                        .frame(width: 36, height: 36)
                        .overlay(
                            Circle()
                                .strokeBorder(.primary, lineWidth: hex == colorHex ? 3 : 0)
                        )
                        .onTapGesture {
                            Haptics.selection()
                            colorHex = hex
                        }
                }
            }
            .padding(.vertical, 4)
        }
    }

    private var reminderSection: some View {
        Section {
            Toggle("Daily reminder", isOn: $reminderEnabled.animation())
            if reminderEnabled {
                DatePicker(
                    "Time",
                    selection: $reminderTime,
                    displayedComponents: .hourAndMinute
                )
            }
        } footer: {
            if reminderEnabled && notifications.authorizationStatus == .denied {
                Text("Notifications are turned off for this app. Enable them in Settings to receive reminders.")
                    .foregroundStyle(.orange)
            }
        }
    }

    // MARK: - Actions

    private func loadIfEditing() {
        guard let habit, name.isEmpty else { return }
        name = habit.wrappedName
        iconName = habit.wrappedIconName
        colorHex = habit.wrappedColorHex
        notes = habit.wrappedNotes
        reminderEnabled = habit.reminderEnabled
        if let time = habit.reminderTime { reminderTime = time }
    }

    private func save() {
        let service = HabitService(context: context)
        if let habit {
            service.update(
                habit,
                name: trimmedName,
                iconName: iconName,
                colorHex: colorHex,
                notes: notes,
                reminderEnabled: reminderEnabled,
                reminderTime: reminderTime
            )
        } else {
            service.create(
                name: trimmedName,
                iconName: iconName,
                colorHex: colorHex,
                notes: notes,
                reminderEnabled: reminderEnabled,
                reminderTime: reminderTime
            )
        }
        Haptics.success()
        dismiss()
    }
}

#Preview {
    AddEditHabitView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
        .environmentObject(NotificationManager.shared)
}
