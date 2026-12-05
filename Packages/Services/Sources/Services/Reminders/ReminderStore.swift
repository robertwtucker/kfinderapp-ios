//
// SPDX-FileCopyrightText: (c) 2024 Robert Tucker
// SPDX-License-Identifier: MIT
//

@preconcurrency import EventKit
import Models
import SwiftUI

@MainActor public class ReminderStore {
  let eventStore = EKEventStore()

  func isFullAccessAvailable() -> Bool {
    EKEventStore.authorizationStatus(for: .reminder) == .fullAccess
  }

  func verifyAuthorizationStatus() async throws -> Bool {
    let status = EKEventStore.authorizationStatus(for: .reminder)
    switch status {
    case .fullAccess:
      return true
    case .notDetermined:
      return try await eventStore.requestFullAccessToReminders()
    case .denied, .writeOnly:
      throw ReminderStoreError.accessDenied
    case .restricted:
      throw ReminderStoreError.accessRestricted
    @unknown default:
      throw ReminderStoreError.unknown
    }
  }

  func refreshSources() {
    eventStore.refreshSourcesIfNecessary()
  }

  func records(withExternalId id: String) throws -> [ReminderRecord] {
    guard isFullAccessAvailable() else {
      throw ReminderStoreError.accessDenied
    }
    return try eventStore.calendarItems(withExternalIdentifier: id)
      .compactMap { $0 as? EKReminder }
      .map(ReminderRecord.init)
  }

  func incompleteRecords(markedWith id: String) async throws -> [ReminderRecord] {
    guard isFullAccessAvailable() else {
      throw ReminderStoreError.accessDenied
    }
    let marker = ReminderRecord.markerURL(for: id)
    let predicate = eventStore.predicateForIncompleteReminders(
      withDueDateStarting: nil, ending: nil, calendars: nil)
    // The completion runs off the main actor, so it only passes back
    // identifiers; the reminders are re-read here.
    let localIds: [String] = await withCheckedContinuation { continuation in
      eventStore.fetchReminders(matching: predicate) { @Sendable reminders in
        continuation.resume(
          returning: (reminders ?? [])
            .filter { $0.url == marker }
            .map(\.calendarItemIdentifier))
      }
    }
    return try localIds
      .compactMap { eventStore.calendarItem(withIdentifier: $0) as? EKReminder }
      .map(ReminderRecord.init)
  }

  func create(_ reminder: Reminder) throws -> String {
    guard isFullAccessAvailable() else {
      throw ReminderStoreError.accessDenied
    }
    let ekReminder = EKReminder(eventStore: eventStore)
    try ekReminder.update(using: reminder, in: eventStore)
    try eventStore.save(ekReminder, commit: true)
    // Mark with the external identifier so the usual lookup by external
    // identifier also finds the marker. Some accounts may not assign one
    // right away; a UUID marker is still found by the marker search.
    let id = ekReminder.calendarItemExternalIdentifier ?? UUID().uuidString
    ekReminder.url = ReminderRecord.markerURL(for: id)
    try eventStore.save(ekReminder, commit: true)
    return id
  }

  func update(localId: String, with reminder: Reminder) throws {
    guard isFullAccessAvailable() else {
      throw ReminderStoreError.accessDenied
    }
    let ekReminder = try read(localId: localId)
    try ekReminder.update(using: reminder, in: eventStore)
    try eventStore.save(ekReminder, commit: true)
  }

  func mark(localId: String, with id: String) throws {
    guard isFullAccessAvailable() else {
      throw ReminderStoreError.accessDenied
    }
    let ekReminder = try read(localId: localId)
    ekReminder.url = ReminderRecord.markerURL(for: id)
    try eventStore.save(ekReminder, commit: true)
  }

  func remove(localId: String) throws {
    guard isFullAccessAvailable() else {
      throw ReminderStoreError.accessDenied
    }
    try eventStore.remove(try read(localId: localId), commit: true)
  }

  private func read(localId: String) throws -> EKReminder {
    guard
      let ekReminder = eventStore.calendarItem(withIdentifier: localId)
        as? EKReminder
    else {
      throw ReminderStoreError.failedReadingReminder
    }
    return ekReminder
  }
}

extension ReminderRecord {
  init(_ ekReminder: EKReminder) throws {
    self.init(
      localId: ekReminder.calendarItemIdentifier,
      externalId: ekReminder.calendarItemExternalIdentifier,
      url: ekReminder.url,
      reminder: try Reminder(with: ekReminder))
  }
}
