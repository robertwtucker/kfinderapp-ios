//
// SPDX-FileCopyrightText: (c) 2026 Robert Tucker
// SPDX-License-Identifier: MIT
//

import EventKit
import Foundation
import Models
import Testing

@testable import Services

@MainActor
final class FakeReminderStore: ReminderStoring {
  var authorization: Result<Bool, ReminderStoreError> = .success(true)
  var reminders: [Reminder.ID: Reminder] = [:]
  var fetchError: ReminderStoreError?

  func isFullAccessAvailable() -> Bool { (try? authorization.get()) == true }

  func verifyAuthorizationStatus() async throws -> Bool {
    try authorization.get()
  }

  func fetch(with id: String) throws -> Reminder? {
    if let fetchError { throw fetchError }
    return reminders[id]
  }

  func save(_ reminder: Reminder) throws -> Reminder.ID {
    reminders[reminder.id] = reminder
    return reminder.id
  }

  func remove(with id: Reminder.ID) throws {
    reminders[id] = nil
  }
}

@Suite("ReminderManager")
@MainActor
struct ReminderManagerTests {
  let store = FakeReminderStore()
  let preferences = UserPreferences()
  let center = NotificationCenter()
  let manager: ReminderManager

  let storedId = "stored-id"
  let reminder = Reminder(
    id: "stored-id", title: "PT/INR Test",
    dueDate: Date(timeIntervalSince1970: 1_800_000_000))

  init() {
    preferences.setProTimeReminders = true
    preferences.proTimeReminderId = storedId
    manager = ReminderManager(
      store: store, preferences: preferences, notificationCenter: center)
  }

  // MARK: Setup

  @Test("loads the stored reminder when access is granted")
  func loadsStoredReminder() async throws {
    store.reminders[storedId] = reminder

    try await manager.setupReminders()

    #expect(manager.reminder == reminder)
    #expect(manager.isAccessDenied == false)
  }

  @Test("keeps the stored ID when the reminder hasn't synced to this device yet")
  func keepsIdWhenReminderMissing() async throws {
    try await manager.setupReminders()

    #expect(manager.reminder == nil)
    #expect(preferences.proTimeReminderId == storedId)
  }

  @Test("keeps the stored ID when the reminder can't be read")
  func keepsIdWhenReminderUnreadable() async throws {
    store.fetchError = .reminderHasNoDueDate

    try await manager.setupReminders()

    #expect(manager.reminder == nil)
    #expect(preferences.proTimeReminderId == storedId)
  }

  @Test(
    "records denied access per device without touching synced preferences",
    arguments: [ReminderStoreError.accessDenied, .accessRestricted, .unknown])
  func deniedAccessIsPerDevice(error: ReminderStoreError) async throws {
    store.authorization = .failure(error)

    try await manager.setupReminders()

    #expect(manager.isAccessDenied)
    #expect(preferences.setProTimeReminders)
    #expect(preferences.proTimeReminderId == storedId)
  }

  @Test("records access refused at the prompt per device")
  func refusedAtPrompt() async throws {
    store.authorization = .success(false)

    try await manager.setupReminders()

    #expect(manager.isAccessDenied)
    #expect(preferences.setProTimeReminders)
  }

  // MARK: Save

  @Test("saving stores the new reminder's ID and loads it")
  func saveStoresId() async throws {
    let new = Reminder(title: "Next test", dueDate: .now)

    try await manager.save(new)

    #expect(preferences.proTimeReminderId == new.id)
    #expect(manager.reminder == new)
  }

  // MARK: Store changes

  @Test("keeps listening after a change arrives with no reminder loaded")
  func listenerSurvivesNoReminder() async throws {
    let listener = Task { await manager.listenForReminderChanges() }
    defer { listener.cancel() }

    // First change: nothing loaded, nothing in the store yet.
    await postChange()
    // The reminder syncs in; the next change should pick it up.
    store.reminders[storedId] = reminder
    await postChange(until: { manager.reminder == reminder })

    #expect(manager.reminder == reminder)
  }

  @Test("applies edits made in the Reminders app")
  func listenerAppliesEdits() async throws {
    store.reminders[storedId] = reminder
    try await manager.setupReminders()
    let listener = Task { await manager.listenForReminderChanges() }
    defer { listener.cancel() }

    var edited = reminder
    edited.isCompleted = true
    store.reminders[storedId] = edited
    await postChange(until: { manager.reminder == edited })

    #expect(manager.reminder == edited)
  }

  @Test("keeps the stored ID when the reminder disappears from this device")
  func listenerKeepsIdWhenReminderMissing() async throws {
    store.reminders[storedId] = reminder
    try await manager.setupReminders()
    let listener = Task { await manager.listenForReminderChanges() }
    defer { listener.cancel() }

    store.reminders[storedId] = nil
    await postChange(until: { manager.reminder == nil })

    #expect(manager.reminder == nil)
    #expect(preferences.proTimeReminderId == storedId)
  }

  // MARK: Helpers

  /// Posts `EKEventStoreChanged` until `condition` holds (about 1 s at most).
  /// Reposting covers the listener task not having subscribed yet.
  private func postChange(until condition: () -> Bool = { false }) async {
    for _ in 0..<50 {
      center.post(name: .EKEventStoreChanged, object: nil)
      try? await Task.sleep(for: .milliseconds(20))
      if condition() { return }
    }
  }
}
