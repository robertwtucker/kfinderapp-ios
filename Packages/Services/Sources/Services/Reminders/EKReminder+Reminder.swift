//
// SPDX-FileCopyrightText: (c) 2024 Robert Tucker
// SPDX-License-Identifier: MIT
//

import EventKit
import Foundation
import Models

extension EKReminder {
  /// Writes `reminder` to this EventKit reminder. The date goes to both
  /// `dueDateComponents` and an alarm, the way the Reminders app writes it,
  /// so the two never disagree.
  func update(using reminder: Reminder, in store: EKEventStore) throws {
    title = reminder.title
    notes = reminder.notes
    isCompleted = reminder.isCompleted
    // Only a new reminder gets a list. An existing one stays in the list
    // the user keeps it in.
    if calendar == nil {
      guard let defaultCalendar = store.defaultCalendarForNewReminders() else {
        throw ReminderStoreError.failedReadingCalendar
      }
      calendar = defaultCalendar
    }
    let localCalendar = Calendar.current
    var due = localCalendar.dateComponents(
      [.year, .month, .day, .hour, .minute], from: reminder.dueDate)
    due.timeZone = localCalendar.timeZone
    dueDateComponents = due
    alarms?.forEach { alarm in
      guard let absoluteDate = alarm.absoluteDate else { return }
      let comparison = localCalendar.compare(
        reminder.dueDate, to: absoluteDate, toGranularity: .minute)
      if comparison != .orderedSame {
        removeAlarm(alarm)
      }
    }
    if !hasAlarms {
      addAlarm(EKAlarm(absoluteDate: reminder.dueDate))
    }
  }
}
