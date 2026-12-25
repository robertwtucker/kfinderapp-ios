//
// SPDX-FileCopyrightText: (c) 2026 Robert Tucker
// SPDX-License-Identifier: MIT
//

import Testing

@testable import KFinder

@Suite("AnalyticsEvent")
struct AnalyticsEventTests {
  // The full list of what KFinder sends. Adding to it needs Robert's
  // approval; see "When to ask first" in docs/PRODUCT.md.
  @Test(
    "sends only the approved names and values",
    arguments: [
      (.appLaunched, "app.launched"),
      (.searchCompleted(.results), "search.completed outcome=results"),
      (.searchCompleted(.none), "search.completed outcome=none"),
      (.searchCompleted(.failed), "search.completed outcome=failed"),
      (.foodOpened(.search), "food.opened source=search"),
      (.foodOpened(.recent), "food.opened source=recent"),
      (.reminderAdded, "reminder.added"),
      (.reminderEdited, "reminder.edited"),
      (.reminderCompleted, "reminder.completed"),
      (.remindersToggled(enabled: true), "reminders.toggled enabled=true"),
      (.remindersToggled(enabled: false), "reminders.toggled enabled=false"),
      (.targetChanged, "target.changed")
    ] as [(AnalyticsEvent, String)])
  func approvedEvents(event: AnalyticsEvent, sent: String) {
    let parameters = event.parameters.map { " \($0.key)=\($0.value)" }
    #expect(event.name + parameters.joined() == sent)
  }
}
