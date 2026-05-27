//
//  NotificationManager.swift
//  HabitTracker
//
//  Owns everything to do with local notifications: authorization, scheduling a
//  daily repeating reminder per habit, and presenting banners while the app is
//  in the foreground. Each reminder's identifier is the habit's UUID so it can
//  be replaced or cancelled deterministically.
//

import Foundation
import UserNotifications

@MainActor
final class NotificationManager: NSObject, ObservableObject {
    static let shared = NotificationManager()

    @Published private(set) var authorizationStatus: UNAuthorizationStatus = .notDetermined

    private let center = UNUserNotificationCenter.current()

    private override init() {
        super.init()
        center.delegate = self
    }

    /// Call once at launch to wire up the delegate and read current status.
    func configure() {
        Task { await refreshAuthorizationStatus() }
    }

    // MARK: - Authorization

    @discardableResult
    func requestAuthorization() async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            await refreshAuthorizationStatus()
            return granted
        } catch {
            return false
        }
    }

    func refreshAuthorizationStatus() async {
        let settings = await center.notificationSettings()
        authorizationStatus = settings.authorizationStatus
    }

    // MARK: - Scheduling

    /// Schedules (or replaces) a daily reminder for the habit at the given time.
    func scheduleReminder(for habit: Habit, at time: Date) {
        let identifier = habit.wrappedId.uuidString
        cancelReminder(identifier: identifier)

        let content = UNMutableNotificationContent()
        content.title = habit.wrappedName.isEmpty ? "Habit reminder" : habit.wrappedName
        content.body = "Don't break your streak — time to check in."
        content.sound = .default

        let components = Calendar.app.dateComponents([.hour, .minute], from: time)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)

        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: trigger
        )

        center.add(request)
    }

    func cancelReminder(for habit: Habit) {
        cancelReminder(identifier: habit.wrappedId.uuidString)
    }

    private func cancelReminder(identifier: String) {
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
    }
}

// MARK: - Foreground presentation

extension NotificationManager: UNUserNotificationCenterDelegate {
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }
}
