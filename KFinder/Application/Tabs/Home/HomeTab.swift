//
// SPDX-FileCopyrightText: (c) 2024 Robert Tucker
// SPDX-License-Identifier: MIT
//

import DesignSystem
import Services
import SwiftUI

struct HomeTab: View {
  @Environment(\.colorScheme) private var colorScheme
  @Environment(ReminderManager.self) private var reminderManager
  @Environment(ErrorHandling.self) private var errorHandling

  var body: some View {
    NavigationStack {
      ScrollView(Axis.Set.vertical, showsIndicators: false) {
        VStack(alignment: .leading, spacing: 16) {
          Group {
            Text("home.section.welcome")
              .style(.sectionHeader)
            TestingStatusCardView()
          }
          Group {
            Text("home.section.recentFoods")
              .style(.sectionHeader)
            RecentFoodsListView()
              .accentColor(.appForeground(for: colorScheme))
          }
        }
        .padding()
      }
      .refreshable {
        do {
          try await reminderManager.refresh()
        } catch {
          errorHandling.handle(error: error)
        }
      }
      .background(Color.appBaseBackground(for: colorScheme))
    }
  }
}

#if DEBUG
  #Preview {
    HomeTab()
      .environment(UserPreferences.shared)
      .environment(ReminderManager.shared)
      .environment(ErrorHandling())
      .modelContainer(previewContainer)
  }
#endif
