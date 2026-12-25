//
// SPDX-FileCopyrightText: (c) 2024 Robert Tucker
// SPDX-License-Identifier: MIT
//

import Models
import Services
import SwiftData
import SwiftUI

@main
struct KFinderApp: App {
  let container: ModelContainer

  var body: some Scene {
    WindowGroup {
      ContentView()
        .modelContainer(container)
    }
  }

  init() {
    Analytics.start()
    Analytics.send(.appLaunched)

    do {
      container = try ModelContainer(
        for: FoodItem.self, RecentFood.self, UserSettings.self)
    } catch {
      fatalError("Failed to create ModelContainer: \(error)")
    }
    RecentFoodMigrator.migrateIfNeeded(in: container)
    UserPreferences.shared.configure(with: container)
  }
}
