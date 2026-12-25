//
// SPDX-FileCopyrightText: (c) 2026 Robert Tucker
// SPDX-License-Identifier: MIT
//

import TelemetryDeck

/// Everything KFinder reports about how it's used. Events carry only fixed
/// values, never free text or numbers, so foods, search terms, Vitamin K
/// amounts, and targets can't be sent. See docs/PRODUCT.md.
enum AnalyticsEvent: Equatable {
  enum SearchOutcome: String {
    case results, none, failed
  }

  enum FoodSource: String {
    case search, recent
  }

  case appLaunched
  case searchCompleted(SearchOutcome)
  case foodOpened(FoodSource)
  case reminderAdded
  case reminderEdited
  case reminderCompleted
  case remindersToggled(enabled: Bool)
  case targetChanged

  var name: String {
    switch self {
    case .appLaunched: return "app.launched"
    case .searchCompleted: return "search.completed"
    case .foodOpened: return "food.opened"
    case .reminderAdded: return "reminder.added"
    case .reminderEdited: return "reminder.edited"
    case .reminderCompleted: return "reminder.completed"
    case .remindersToggled: return "reminders.toggled"
    case .targetChanged: return "target.changed"
    }
  }

  var parameters: [String: String] {
    switch self {
    case .searchCompleted(let outcome): return ["outcome": outcome.rawValue]
    case .foodOpened(let source): return ["source": source.rawValue]
    case .remindersToggled(let enabled): return ["enabled": String(enabled)]
    case .appLaunched, .reminderAdded, .reminderEdited, .reminderCompleted,
      .targetChanged:
      return [:]
    }
  }
}

enum Analytics {
  // Identifies the TelemetryDeck organization. It isn't a secret.
  private static let namespace = "dev.eclectic"

  /// Does nothing without an app ID, so builds without one send nothing.
  static func start() {
    guard let appId = Secrets.TelemetryDeck.appId, !appId.isEmpty else {
      return
    }
    let config = TelemetryDeck.Config(appID: appId, namespace: namespace)
    // TelemetryDeck holds events sent before this finishes.
    Task { try? await TelemetryDeck.initialize(configuration: config) }
  }

  static func send(_ event: AnalyticsEvent) {
    guard Secrets.TelemetryDeck.appId?.isEmpty == false else { return }
    TelemetryDeck.event(
      event.name, parameters: EventParameters(event.parameters))
  }
}
