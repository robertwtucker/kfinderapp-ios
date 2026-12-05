//
// SPDX-FileCopyrightText: (c) 2026 Robert Tucker
// SPDX-License-Identifier: MIT
//

import Foundation
import Models

/// A reminder in the store, with the identifiers KFinder uses to find it.
struct ReminderRecord: Equatable {
  /// `calendarItemIdentifier`: stable on this device only.
  var localId: String
  /// `calendarItemExternalIdentifier`: shared across devices, but not
  /// unique, and it can change.
  var externalId: String?
  /// KFinder's marker (see `markerURL(for:)`), or whatever URL the user set.
  var url: URL?
  var reminder: Reminder

  /// The marker KFinder writes to its reminder's URL. It travels with the
  /// reminder through iCloud, so it still identifies the reminder if the
  /// external identifier changes.
  static func markerURL(for id: String) -> URL {
    URL(string: "kfinder://test-reminder")!.appending(component: id)
  }
}

/// The EventKit operations `ReminderManager` depends on. `ReminderStore` is
/// the live implementation; tests substitute an in-memory store.
@MainActor
protocol ReminderStoring {
  func isFullAccessAvailable() -> Bool
  func verifyAuthorizationStatus() async throws -> Bool
  /// Asks EventKit to pull from remote sources (iCloud) if its data is out
  /// of date. Anything new arrives later as `EKEventStoreChanged`.
  func refreshSources()
  func records(withExternalId id: String) throws -> [ReminderRecord]
  /// Incomplete reminders whose URL is the marker for `id`.
  func incompleteRecords(markedWith id: String) async throws -> [ReminderRecord]
  /// Creates the reminder and marks it. Returns the marker's ID.
  func create(_ reminder: Reminder) throws -> String
  func update(localId: String, with reminder: Reminder) throws
  func mark(localId: String, with id: String) throws
  func remove(localId: String) throws
}

extension ReminderStore: ReminderStoring {}
