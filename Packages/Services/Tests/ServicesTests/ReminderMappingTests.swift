//
// SPDX-FileCopyrightText: (c) 2026 Robert Tucker
// SPDX-License-Identifier: MIT
//

import EventKit
import Foundation
import Models
import Testing

@testable import Services

/// How KFinder's `Reminder` maps to and from an `EKReminder`. The cases come
/// from what the Reminders app was seen writing on a device: it keeps
/// `dueDateComponents` and the alarm together, and turning off Time leaves
/// a date-only due date with no alarm.
@Suite("Reminder mapping")
struct ReminderMappingTests {
  let store = EKEventStore()
  let chicago = TimeZone(identifier: "America/Chicago")!

  /// Jan 9, 2027, 8:00 AM in Chicago.
  let jan9 = Date(timeIntervalSince1970: 1_799_503_200)
  /// Dec 28, 2026, 8:00 AM in Chicago.
  let dec28 = Date(timeIntervalSince1970: 1_798_466_400)

  func components(
    _ year: Int, _ month: Int, _ day: Int, hour: Int? = nil, minute: Int? = nil,
    timeZone: TimeZone? = nil
  ) -> DateComponents {
    DateComponents(
      timeZone: timeZone, year: year, month: month, day: day, hour: hour,
      minute: minute)
  }

  func ekReminder(due: DateComponents? = nil, alarm: Date? = nil) -> EKReminder {
    let ekReminder = EKReminder(eventStore: store)
    ekReminder.title = "PT/INR Test"
    ekReminder.dueDateComponents = due
    if let alarm {
      ekReminder.addAlarm(EKAlarm(absoluteDate: alarm))
    }
    return ekReminder
  }

  // MARK: Reading

  @Test("reads the alarm when there is one")
  func readsAlarm() throws {
    let reminder = try Reminder(with: ekReminder(alarm: jan9))

    #expect(reminder.dueDate == jan9)
  }

  @Test("prefers the alarm when it disagrees with the due date")
  func alarmWinsOverDueDate() throws {
    // KFinder used to move only the alarm, leaving the due date behind.
    let due = components(2026, 12, 28, hour: 8, minute: 0, timeZone: chicago)

    let reminder = try Reminder(with: ekReminder(due: due, alarm: jan9))

    #expect(reminder.dueDate == jan9)
  }

  @Test("reads the due date when there's no alarm")
  func readsDueDateWithoutAlarm() throws {
    let due = components(2026, 12, 28, hour: 8, minute: 0, timeZone: chicago)

    let reminder = try Reminder(with: ekReminder(due: due))

    #expect(reminder.dueDate == dec28)
  }

  @Test("reads a date-only due date as 8:00 AM that day")
  func readsDateOnlyDueDate() throws {
    // Time turned off in the Reminders app: no time, no time zone, no alarm.
    let reminder = try Reminder(with: ekReminder(due: components(2026, 12, 28)))

    let expected = Calendar.current.date(
      from: components(2026, 12, 28, hour: 8, minute: 0))
    #expect(reminder.dueDate == expected)
  }

  @Test("fails when the reminder has neither a due date nor an alarm")
  func failsWithoutAnyDate() {
    #expect(throws: ReminderStoreError.reminderHasNoDueDate) {
      try Reminder(with: ekReminder())
    }
  }

  // MARK: Writing

  @Test("writes the due date and an alarm at the same minute")
  func writesDueDateAndAlarm() throws {
    let ekReminder = ekReminder()
    ekReminder.calendar = EKCalendar(for: .reminder, eventStore: store)

    try ekReminder.update(
      using: Reminder(title: "PT/INR Test", dueDate: jan9), in: store)

    let due = try #require(ekReminder.dueDateComponents)
    #expect(due.hour != nil && due.minute != nil && due.timeZone != nil)
    #expect(Calendar.current.date(from: due) == jan9)
    #expect(ekReminder.alarms?.compactMap(\.absoluteDate) == [jan9])
  }

  @Test("moves both the due date and the alarm when the date changes")
  func replacesBothDates() throws {
    // The state the Reminders app leaves: both dates on Dec 28.
    let ekReminder = ekReminder(
      due: components(2026, 12, 28, hour: 8, minute: 0, timeZone: chicago),
      alarm: dec28)
    ekReminder.calendar = EKCalendar(for: .reminder, eventStore: store)

    try ekReminder.update(
      using: Reminder(title: "PT/INR Test", dueDate: jan9), in: store)

    #expect(ekReminder.dueDateComponents.flatMap(Calendar.current.date) == jan9)
    #expect(ekReminder.alarms?.compactMap(\.absoluteDate) == [jan9])
  }

  @Test("keeps the reminder in the list it's in")
  func keepsList() throws {
    let ekReminder = ekReminder(alarm: dec28)
    let list = EKCalendar(for: .reminder, eventStore: store)
    ekReminder.calendar = list

    try ekReminder.update(
      using: Reminder(title: "PT/INR Test", dueDate: jan9), in: store)

    #expect(ekReminder.calendar === list)
  }
}
