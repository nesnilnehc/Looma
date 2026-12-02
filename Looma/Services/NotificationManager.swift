//
//  NotificationManager.swift
//  Looma
//
//  Created by NESNILNEHC on 2025/10/30.
//

import Combine
import Foundation
import UserNotifications
import SwiftUI

@MainActor
class NotificationManager: ObservableObject {
    static let shared = NotificationManager()

    @Published var isAuthorized = false
    @Published var notificationsEnabled = false

    private init() {
        Task {
            await checkAuthorization()
        }
    }

    // MARK: - Authorization

    func requestAuthorization() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .badge, .sound])

            await MainActor.run {
                isAuthorized = granted
                if granted {
                    notificationsEnabled = true
                }
            }

            return granted
        } catch {
            print("Notification authorization error: \(error)")
            return false
        }
    }

    func checkAuthorization() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()

        await MainActor.run {
            isAuthorized = settings.authorizationStatus == .authorized
        }
    }

    // MARK: - Daily Reminder

    func scheduleDailyReminder(at time: DateComponents) async {
        // Cancel existing reminders
        await cancelDailyReminder()

        let content = UNMutableNotificationContent()
        content.title = "Time for Reflection"
        content.body = "Take a moment to check in with yourself and reflect on your day"
        content.sound = .default
        content.categoryIdentifier = "DAILY_REFLECTION"

        let trigger = UNCalendarNotificationTrigger(dateMatching: time, repeats: true)
        let request = UNNotificationRequest(
            identifier: "daily-reminder",
            content: content,
            trigger: trigger
        )

        do {
            try await UNUserNotificationCenter.current().add(request)
            print("Daily reminder scheduled for \(time.hour ?? 0):\(time.minute ?? 0)")
        } catch {
            print("Failed to schedule notification: \(error)")
        }
    }

    func cancelDailyReminder() async {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: ["daily-reminder"]
        )
    }

    // MARK: - Streak Reminder

    func scheduleStreakReminder() async {
        let content = UNMutableNotificationContent()
        content.title = "Keep Your Streak Going! 🔥"
        content.body = "You haven't reflected today. Don't break your streak!"
        content.sound = .default

        // Trigger at 8 PM if no reflection today
        var dateComponents = DateComponents()
        dateComponents.hour = 20
        dateComponents.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(
            identifier: "streak-reminder",
            content: content,
            trigger: trigger
        )

        do {
            try await UNUserNotificationCenter.current().add(request)
        } catch {
            print("Failed to schedule streak reminder: \(error)")
        }
    }

    func cancelStreakReminder() async {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: ["streak-reminder"]
        )
    }

    // MARK: - Custom Reminders

    func scheduleCustomReminder(title: String, body: String, date: Date) async {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date),
            repeats: false
        )

        let identifier = "custom-\(UUID().uuidString)"
        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: trigger
        )

        do {
            try await UNUserNotificationCenter.current().add(request)
        } catch {
            print("Failed to schedule custom reminder: \(error)")
        }
    }

    // MARK: - Utility

    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        notificationsEnabled = false
    }

    func getPendingNotifications() async -> [UNNotificationRequest] {
        return await UNUserNotificationCenter.current().pendingNotificationRequests()
    }
}

// MARK: - Settings View

struct NotificationSettingsView: View {
    @StateObject private var manager = NotificationManager.shared
    @State private var selectedHour = 20
    @State private var selectedMinute = 0
    @State private var showingTimePicker = false

    var body: some View {
        List {
            Section {
                Toggle("Enable Daily Reminders", isOn: $manager.notificationsEnabled)
                    .onChange(of: manager.notificationsEnabled) { _, newValue in
                        if newValue {
                            Task {
                                if !manager.isAuthorized {
                                    let granted = await manager.requestAuthorization()
                                    if !granted {
                                        manager.notificationsEnabled = false
                                    }
                                }
                            }
                        } else {
                            Task {
                                await manager.cancelDailyReminder()
                            }
                        }
                    }

                if manager.notificationsEnabled {
                    Button {
                        showingTimePicker = true
                    } label: {
                        HStack {
                            Text("Reminder Time")
                            Spacer()
                            Text(String(format: "%02d:%02d", selectedHour, selectedMinute))
                                .foregroundColor(.secondary)
                        }
                    }
                }
            } header: {
                Text("Daily Reflection")
            } footer: {
                Text("Get reminded to reflect on your day at a specific time")
            }

            Section {
                Button("Test Notification") {
                    sendTestNotification()
                }
            }
        }
        .navigationTitle("Notifications")
        .sheet(isPresented: $showingTimePicker) {
            TimePickerSheet(
                hour: $selectedHour,
                minute: $selectedMinute,
                onSave: {
                    Task {
                        var components = DateComponents()
                        components.hour = selectedHour
                        components.minute = selectedMinute
                        await manager.scheduleDailyReminder(at: components)
                    }
                }
            )
        }
    }

    private func sendTestNotification() {
        Task {
            let content = UNMutableNotificationContent()
            content.title = "Test Notification"
            content.body = "This is a test notification from Looma"
            content.sound = .default

            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 2, repeats: false)
            let request = UNNotificationRequest(
                identifier: "test",
                content: content,
                trigger: trigger
            )

            try? await UNUserNotificationCenter.current().add(request)
        }
    }
}

struct TimePickerSheet: View {
    @Binding var hour: Int
    @Binding var minute: Int
    let onSave: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                HStack(spacing: 0) {
                    Picker("Hour", selection: $hour) {
                        ForEach(0..<24) { hour in
                            Text(String(format: "%02d", hour))
                                .tag(hour)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(width: 100)

                    Text(":")
                        .font(.largeTitle)

                    Picker("Minute", selection: $minute) {
                        ForEach(0..<60) { minute in
                            Text(String(format: "%02d", minute))
                                .tag(minute)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(width: 100)
                }
                .padding()
            }
            .navigationTitle("Set Time")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave()
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    NotificationSettingsView()
}
