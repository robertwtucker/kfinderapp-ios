//
// SPDX-FileCopyrightText: (c) 2026 Robert Tucker
// SPDX-License-Identifier: MIT
//

import Models

/// The EventKit operations `ReminderManager` depends on. `ReminderStore` is
/// the live implementation; tests substitute an in-memory store.
@MainActor
protocol ReminderStoring {
  func isFullAccessAvailable() -> Bool
  func verifyAuthorizationStatus() async throws -> Bool
  func fetch(with id: String) throws -> Reminder?
  func save(_ reminder: Reminder) throws -> Reminder.ID
  func remove(with id: Reminder.ID) throws
}

extension ReminderStore: ReminderStoring {}
