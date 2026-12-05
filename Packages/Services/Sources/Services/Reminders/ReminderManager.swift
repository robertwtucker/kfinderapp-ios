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
  /// The last lookup finished without finding the stored reminder on this
  /// device. It may still be syncing, or it was deleted; KFinder can't tell.
  public private(set) var isReminderMissing = false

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

  /// Pull to refresh: checks access again (it may have been granted in
  /// Settings), asks EventKit to sync, and reloads. Anything the sync
  /// brings in later arrives through the store-changed listener.
  public func refresh() async throws {
    guard preferences.setProTimeReminders else { return }
    guard try await verifyAccess() else { return }
    reminderStore.refreshSources()
    await loadStoredReminder()
  }

  /// Saves `reminder`. A reminder with the stored ID is an edit and
  /// updates the reminder that ID resolves to; anything else creates a new
  /// reminder and stores its ID.
  public func save(_ reminder: Reminder) async throws {
    guard reminderStore.isFullAccessAvailable() else {
      throw ReminderStoreError.accessDenied
    }
    let storedId = preferences.proTimeReminderId
    if !storedId.isEmpty, reminder.id == storedId {
      // An edit must never fall through to creating a second reminder.
      guard let record = try await resolve(storedId) else {
        throw ReminderStoreError.failedReadingReminder
      }
      logger.debug("[RM] Updating Reminder(id: \(storedId))")
      try reminderStore.update(localId: record.localId, with: reminder)
    } else {
      let id = try reminderStore.create(reminder)
      logger.debug("[RM] Created Reminder(id: \(id)), replacing \(storedId)")
      preferences.proTimeReminderId = id
    }
    await loadStoredReminder()
  }

  public func remove(with id: String) async throws {
    guard reminderStore.isFullAccessAvailable() else {
      throw ReminderStoreError.accessDenied
    }
    if let record = try await resolve(id) {
      try reminderStore.remove(localId: record.localId)
    }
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
      if var found = try await resolve(reminderId)?.reminder {
        found.id = reminderId
        reminder = found
      } else {
        logger.debug("[RM] Reminder(id: \(reminderId)) not found on this device")
        reminder = nil
      }
    } catch {
      logger.error(
        "[RM] Error fetching Reminder(id: \(reminderId)): \(error)")
      reminder = nil
    }
    isReminderMissing = reminder == nil
  }

  /// Finds the reminder for `id`, KFinder's marker ID (the reminder's
  /// external identifier when it was created):
  /// 1. By external identifier, keeping only the match carrying the marker.
  ///    A match with no URL predates markers; it's marked and used.
  /// 2. By searching incomplete reminders for the marker, in case the
  ///    external identifier changed.
  private func resolve(_ id: String) async throws -> ReminderRecord? {
    let marker = ReminderRecord.markerURL(for: id)
    let matches = try reminderStore.records(withExternalId: id)
    if let marked = matches.first(where: { $0.url == marker }) {
      return marked
    }
    if let unmarked = matches.first(where: { $0.url == nil }) {
      logger.debug("[RM] Marking Reminder(id: \(id)) created before markers")
      try reminderStore.mark(localId: unmarked.localId, with: id)
      return unmarked
    }
    return try await reminderStore.incompleteRecords(markedWith: id).first
  }
}
