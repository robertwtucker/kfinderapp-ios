//
// SPDX-FileCopyrightText: (c) 2026 Robert Tucker
// SPDX-License-Identifier: MIT
//

import EventKit
import Foundation
import Models
import Testing

@testable import Services

/// An in-memory reminder store. Items keep EventKit's separate identifiers
/// so tests can set up duplicates, changed external IDs, and old reminders
/// without a marker.
@MainActor
final class FakeReminderStore: ReminderStoring {
  var authorization: Result<Bool, ReminderStoreError> = .success(true)
  var fetchError: ReminderStoreError?
  var assignsExternalIds = true
  private(set) var refreshCount = 0
  private(set) var items: [ReminderRecord] = []
  private var nextId = 0

  @discardableResult
  func add(_ reminder: Reminder, externalId: String?, url: URL?) -> String {
    nextId += 1
    let localId = "local-\(nextId)"
    items.append(
      ReminderRecord(
        localId: localId, externalId: externalId, url: url, reminder: reminder))
    return localId
  }

  func isFullAccessAvailable() -> Bool { (try? authorization.get()) == true }

  func verifyAuthorizationStatus() async throws -> Bool {
    try authorization.get()
  }

  func refreshSources() { refreshCount += 1 }

  func records(withExternalId id: String) throws -> [ReminderRecord] {
    if let fetchError { throw fetchError }
    return items.filter { $0.externalId == id }
  }

  func incompleteRecords(markedWith id: String) async throws -> [ReminderRecord] {
    if let fetchError { throw fetchError }
    return items.filter {
      !$0.reminder.isCompleted && $0.url == ReminderRecord.markerURL(for: id)
    }
  }

  func create(_ reminder: Reminder) throws -> String {
    let externalId = assignsExternalIds ? "external-\(nextId + 1)" : nil
    let id = externalId ?? "uuid-\(nextId + 1)"
    add(reminder, externalId: externalId, url: ReminderRecord.markerURL(for: id))
    return id
  }

  func update(localId: String, with reminder: Reminder) throws {
    items[try index(of: localId)].reminder = reminder
  }

  func mark(localId: String, with id: String) throws {
    items[try index(of: localId)].url = ReminderRecord.markerURL(for: id)
  }

  func remove(localId: String) throws {
    items.remove(at: try index(of: localId))
  }

  private func index(of localId: String) throws -> Int {
    guard let index = items.firstIndex(where: { $0.localId == localId }) else {
      throw ReminderStoreError.failedReadingReminder
    }
    return index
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

  var marker: URL { ReminderRecord.markerURL(for: storedId) }

  init() {
    preferences.setProTimeReminders = true
    preferences.proTimeReminderId = storedId
    manager = ReminderManager(
      store: store, preferences: preferences, notificationCenter: center)
  }

  // MARK: Setup

  @Test("loads the stored reminder when access is granted")
  func loadsStoredReminder() async throws {
    store.add(reminder, externalId: storedId, url: marker)

    try await manager.setupReminders()

    #expect(manager.reminder == reminder)
    #expect(manager.isAccessDenied == false)
    #expect(manager.isReminderMissing == false)
  }

  @Test("keeps the stored ID when the reminder hasn't synced to this device yet")
  func keepsIdWhenReminderMissing() async throws {
    try await manager.setupReminders()

    #expect(manager.reminder == nil)
    #expect(manager.isReminderMissing)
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

  @Test("refresh asks the store to sync, then reloads the reminder")
  func refreshSyncsAndReloads() async throws {
    try await manager.setupReminders()
    #expect(manager.isReminderMissing)
    // The reminder syncs in from another device.
    store.add(reminder, externalId: storedId, url: marker)

    try await manager.refresh()

    #expect(store.refreshCount == 1)
    #expect(manager.reminder == reminder)
    #expect(manager.isReminderMissing == false)
  }

  // MARK: Save

  @Test("creating a reminder stores its ID and marks it")
  func createStoresAndMarksId() async throws {
    let new = Reminder(title: "Next test", dueDate: .now)

    try await manager.save(new)

    let id = preferences.proTimeReminderId
    #expect(id != storedId)
    #expect(store.items.count == 1)
    #expect(store.items.first?.url == ReminderRecord.markerURL(for: id))
    #expect(manager.reminder?.title == new.title)
  }

  @Test("an edit updates the reminder found by its marker")
  func editUpdatesMarkedReminder() async throws {
    store.add(reminder, externalId: "changed", url: marker)
    try await manager.setupReminders()
    var edited = try #require(manager.reminder)
    edited.title = "Edited"

    try await manager.save(edited)

    #expect(store.items.count == 1)
    #expect(store.items.first?.reminder.title == "Edited")
    #expect(preferences.proTimeReminderId == storedId)
  }

  @Test("an edit fails instead of creating a duplicate when the reminder isn't found")
  func editWithoutReminderFails() async throws {
    await #expect(throws: ReminderStoreError.failedReadingReminder) {
      try await manager.save(reminder)
    }

    #expect(store.items.isEmpty)
    #expect(preferences.proTimeReminderId == storedId)
  }

  @Test("a reminder created without an external ID is found by its marker")
  func createWithoutExternalId() async throws {
    store.assignsExternalIds = false
    let new = Reminder(title: "Next test", dueDate: .now)

    try await manager.save(new)

    #expect(manager.reminder?.title == new.title)
  }

  // MARK: Lookup

  @Test("picks the marked reminder when the external ID matches more than one")
  func picksMarkedDuplicate() async throws {
    var other = reminder
    other.title = "Someone else's"
    store.add(other, externalId: storedId, url: URL(string: "https://example.com"))
    store.add(reminder, externalId: storedId, url: marker)

    try await manager.setupReminders()

    #expect(manager.reminder == reminder)
  }

  @Test("marks a reminder created before markers existed")
  func marksLegacyReminder() async throws {
    let localId = store.add(reminder, externalId: storedId, url: nil)

    try await manager.setupReminders()

    #expect(manager.reminder == reminder)
    #expect(store.items.first { $0.localId == localId }?.url == marker)
  }

  @Test("finds the reminder by its marker when the external ID changed")
  func findsByMarker() async throws {
    store.add(reminder, externalId: "changed", url: marker)

    try await manager.setupReminders()

    #expect(manager.reminder == reminder)
  }

  @Test("ignores a reminder with the stored external ID but a different URL")
  func ignoresUnmarkedMatch() async throws {
    store.add(reminder, externalId: storedId, url: URL(string: "https://example.com"))

    try await manager.setupReminders()

    #expect(manager.reminder == nil)
  }

  // MARK: Store changes

  @Test("keeps listening after a change arrives with no reminder loaded")
  func listenerSurvivesNoReminder() async throws {
    let listener = Task { await manager.listenForReminderChanges() }
    defer { listener.cancel() }

    // First change: nothing loaded, nothing in the store yet.
    await postChange()
    // The reminder syncs in; the next change should pick it up.
    store.add(reminder, externalId: storedId, url: marker)
    await postChange(until: { manager.reminder == reminder })

    #expect(manager.reminder == reminder)
    #expect(manager.isReminderMissing == false)
  }

  @Test("applies edits made in the Reminders app")
  func listenerAppliesEdits() async throws {
    let localId = store.add(reminder, externalId: storedId, url: marker)
    try await manager.setupReminders()
    let listener = Task { await manager.listenForReminderChanges() }
    defer { listener.cancel() }

    var edited = reminder
    edited.isCompleted = true
    try store.update(localId: localId, with: edited)
    await postChange(until: { manager.reminder == edited })

    #expect(manager.reminder == edited)
  }

  @Test("keeps the stored ID when the reminder disappears from this device")
  func listenerKeepsIdWhenReminderMissing() async throws {
    let localId = store.add(reminder, externalId: storedId, url: marker)
    try await manager.setupReminders()
    let listener = Task { await manager.listenForReminderChanges() }
    defer { listener.cancel() }

    try store.remove(localId: localId)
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
