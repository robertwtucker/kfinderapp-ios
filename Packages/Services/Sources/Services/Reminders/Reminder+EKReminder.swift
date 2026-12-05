//
// SPDX-FileCopyrightText: (c) 2024 Robert Tucker
// SPDX-License-Identifier: MIT
//

import EventKit
import Models

extension Reminder {
  /// The hour used for a reminder with a date but no time, the same default
  /// time KFinder gives a new reminder.
  static let dateOnlyHour = 8

  /// Reads the date from the alarm, which is what the Reminders app shows
  /// while a reminder has a time. Without an alarm (Time turned off in
  /// Reminders), it falls back to the due date.
  public init(with ekReminder: EKReminder) throws {
    guard
      let dueDate = ekReminder.alarms?.first?.absoluteDate
        ?? Self.date(from: ekReminder.dueDateComponents)
    else {
      throw ReminderStoreError.reminderHasNoDueDate
    }
    self.init(
      id: ekReminder.calendarItemExternalIdentifier, title: ekReminder.title,
      dueDate: dueDate, notes: ekReminder.notes,
      isCompleted: ekReminder.isCompleted)
  }

  private static func date(from components: DateComponents?) -> Date? {
    guard var components else { return nil }
    if components.hour == nil {
      components.hour = dateOnlyHour
      components.minute = 0
    }
    return Calendar.current.date(from: components)
  }
}
