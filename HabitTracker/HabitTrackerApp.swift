//
//  HabitTrackerApp.swift
//  HabitTracker
//
//  App entry point. Injects the Core Data context into the environment and
//  asks for notification permission once the UI is up.
//

import SwiftUI

@main
struct HabitTrackerApp: App {
    private let persistence = PersistenceController.shared
    @StateObject private var notifications = NotificationManager.shared

    init() {
        NotificationManager.shared.configure()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.managedObjectContext, persistence.container.viewContext)
                .environmentObject(notifications)
                .task {
                    await notifications.requestAuthorization()
                }
        }
    }
}
