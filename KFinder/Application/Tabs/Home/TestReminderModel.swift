//
// SPDX-FileCopyrightText: (c) 2024 Robert Tucker
// SPDX-License-Identifier: MIT
//

import Foundation
import Models
import Services

enum TestReminderStatus {
  case disabled
  case noAccess
  case enabled
  case notFound
  case scheduled
}

@MainActor
@Observable class TestReminderModel {
  var reminder: Reminder?
  var isAccessDenied: Bool
  var isReminderMissing: Bool

  init(
    _ reminder: Reminder? = nil, isAccessDenied: Bool = false,
    isReminderMissing: Bool = false
  ) {
    self.reminder = reminder
    self.isAccessDenied = isAccessDenied
    self.isReminderMissing = isReminderMissing
  }

  var status: TestReminderStatus {
    if UserPreferences.shared.setProTimeReminders {
      if isAccessDenied {
        return .noAccess
      } else if reminder == nil && isReminderMissing
        && !UserPreferences.shared.proTimeReminderId.isEmpty {
        return .notFound
      } else if UserPreferences.shared.proTimeReminderId.isEmpty || reminder == nil {
        return .enabled
      } else {
        return .scheduled
      }
    } else {
      return .disabled
    }
  }

  var isDueOn: String {
    guard let reminder = reminder else {
      return "_unset_"
    }
    return Formatter.dueDateFormatter.string(from: reminder.dueDate)
  }

  func isCompleted() -> Bool {
    guard let reminder = reminder else {
      return false
    }
    return reminder.isCompleted
  }

  func isOverDue() -> Bool {
    guard let reminder = reminder else {
      return false
    }
    return reminder.dueDate.compare(Date.now) == .orderedAscending
  }
}
