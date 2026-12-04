//
// SPDX-FileCopyrightText: (c) 2024 Robert Tucker
// SPDX-License-Identifier: MIT
//

@preconcurrency import EventKit
import Models
import OSLog
import SwiftUI

@MainActor
@Observable public class ReminderManager {
  public var reminder: Reminder?
  /// Reminders access is denied or restricted on this device. Kept out of
  /// the synced preferences because access is granted per device.
  public private(set) var isAccessDenied = false

  public static let shared = ReminderManager()
  private let reminderStore: any ReminderStoring
  private let preferences: UserPreferences
  private let notificationCenter: NotificationCenter

  init(
    store: any ReminderStoring = ReminderStore(),
    preferences: UserPreferences = .shared,
    notificationCenter: NotificationCenter = .default
  ) {
    self.reminderStore = store
    self.preferences = preferences
    self.notificationCenter = notificationCenter
  }

  private let logger = Logger(
    subsystem: Bundle.main.bundleIdentifier ?? "dev.eclectic.KFinder",
    category: String(describing: ReminderManager.self))

  public func setupReminders() async throws {
    guard preferences.setProTimeReminders else { return }
    guard try await verifyAccess() else { return }
    await loadStoredReminder()
  }

  public func save(_ reminder: Reminder) async throws {
    guard reminderStore.isFullAccessAvailable() else {
      throw ReminderStoreError.accessDenied
    }
    logger.debug("[RM] Saving reminder with ID: \(reminder.id)")
    let id = try reminderStore.save(reminder)
    logger.debug("[RM] Saved Reminder(id: \(id))")
    preferences.proTimeReminderId = id
    try await fetch(with: id)
  }

  public func fetch(with id: String) async throws {
    guard let reminder = try reminderStore.fetch(with: id) else {
      logger.debug("[RM] Fetch of Reminder(id: \(id)) returned nil")
      self.reminder = nil
      return
    }
    logger.debug("[RM] Fetched Reminder(id: \(id))")
    self.reminder = reminder
  }

  public func remove(with id: String) async throws {
    guard reminderStore.isFullAccessAvailable() else {
      throw ReminderStoreError.accessDenied
    }
    try reminderStore.remove(with: id)
    reminder = nil
    logger.debug("[RM] Removed Reminder(id: \(id))")
  }

  public func listenForReminderChanges() async {
    let notifications = notificationCenter.notifications(
      named: .EKEventStoreChanged
    ).map({ (notification: Notification) in
      notification.name
    })

    for await _ in notifications {
      logger.debug("[RM Listener] Received EKEventStoreChanged notification")
      guard reminderStore.isFullAccessAvailable() else { continue }
      await loadStoredReminder()
    }
  }

  /// Records whether this device can use Reminders. Denial is per-device
  /// state, so it never changes the synced preferences. An authorization
  /// status added in a future iOS (`.unknown`) isn't full access either.
  private func verifyAccess() async throws -> Bool {
    do {
      let granted = try await reminderStore.verifyAuthorizationStatus()
      isAccessDenied = !granted
    } catch ReminderStoreError.accessDenied, ReminderStoreError.accessRestricted,
      ReminderStoreError.unknown {
      isAccessDenied = true
    }
    return !isAccessDenied
  }

  /// Loads the reminder the stored ID points to. A miss doesn't clear the
  /// ID: the ID syncs through CloudKit and the reminder through iCloud
  /// Reminders, so on another device the ID can arrive first. The next
  /// store change tries again.
  private func loadStoredReminder() async {
    let reminderId = preferences.proTimeReminderId
    guard !reminderId.isEmpty else { return }
    do {
      try await fetch(with: reminderId)
    } catch {
      logger.error(
        "[RM] Error fetching Reminder(id: \(reminderId)): \(error)")
      reminder = nil
    }
  }
}
